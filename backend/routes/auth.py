import re
import secrets
from datetime import datetime, timedelta

from flask import Blueprint, request, jsonify
from flask_jwt_extended import (
    create_access_token,
    jwt_required,
    get_jwt_identity,
)
from sqlalchemy.exc import IntegrityError
from werkzeug.security import generate_password_hash, check_password_hash

from extensions import db
from models import User, EmailOutbox
from rabbitmq_service import publish_email_event, rabbitmq_enabled


auth_bp = Blueprint("auth", __name__)

ALLOWED_MIMETYPES = {"image/jpeg", "image/png", "image/webp"}
MAX_IMAGE_SIZE = 800 * 1024

OTP_LENGTH = 6
OTP_EXPIRY_MINUTES = 10
OTP_RESEND_SECONDS = 60
OTP_MAX_ATTEMPTS = 5


class PendingRegistration(db.Model):
    """Temporary registration data; no User row exists until OTP verification."""
    __tablename__ = "pending_registrations"

    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(120), nullable=False)
    email = db.Column(db.String(255), nullable=False, unique=True, index=True)
    password_hash = db.Column(db.String(255), nullable=False)
    otp_hash = db.Column(db.String(255), nullable=False)
    expires_at = db.Column(db.DateTime, nullable=False)
    attempts = db.Column(db.Integer, nullable=False, default=0)
    last_sent_at = db.Column(db.DateTime, nullable=False)
    created_at = db.Column(db.DateTime, nullable=False, default=datetime.utcnow)


def get_current_user():
    user_id = int(get_jwt_identity())
    return db.session.get(User, user_id)


def _normalise_email(value):
    return (value or "").strip().lower()


def _valid_email(email):
    return bool(re.fullmatch(r"[^@\s]+@[^@\s]+\.[^@\s]+", email or ""))


def _new_otp():
    return f"{secrets.randbelow(1_000_000):06d}"


def _queue_otp_email(name, email, otp):
    """Publish the OTP through the existing RabbitMQ -> SES email worker."""
    if not rabbitmq_enabled():
        return False

    return publish_email_event({
        "event_type": "registration_otp",
        "to": email,
        "customer_name": name,
        "otp": otp,
        "expires_minutes": OTP_EXPIRY_MINUTES,
    })


def _send_or_report_otp(pending, otp):
    if _queue_otp_email(pending.name, pending.email, otp):
        return None

    # Allow the user to retry immediately if RabbitMQ publishing failed.
    pending.last_sent_at = datetime.utcnow() - timedelta(
        seconds=OTP_RESEND_SECONDS
    )
    db.session.commit()
    return jsonify({
        "error": "We could not send the verification email right now. Please try again."
    }), 503


# ==========================================
# START REGISTRATION - SEND OTP
# ==========================================

@auth_bp.route("/register", methods=["POST"])
def register():
    data = request.get_json(silent=True) or {}

    name = (data.get("name") or "").strip()
    email = _normalise_email(data.get("email"))
    password = data.get("password") or ""

    if not name or len(name) > 120:
        return jsonify({"error": "Please enter a valid name."}), 400

    if not _valid_email(email) or len(email) > 255:
        return jsonify({"error": "Please enter a valid email address."}), 400

    if len(password) < 8:
        return jsonify({"error": "Password must contain at least 8 characters."}), 400

    if User.query.filter_by(email=email).first():
        return jsonify({"error": "An account with this email already exists."}), 409

    if not rabbitmq_enabled():
        return jsonify({
            "error": "Email verification is temporarily unavailable. Please try again later."
        }), 503

    now = datetime.utcnow()
    pending = PendingRegistration.query.filter_by(email=email).first()

    if pending and (now - pending.last_sent_at).total_seconds() < OTP_RESEND_SECONDS:
        wait_seconds = OTP_RESEND_SECONDS - int(
            (now - pending.last_sent_at).total_seconds()
        )
        return jsonify({
            "error": f"Please wait {max(1, wait_seconds)} seconds before requesting another code."
        }), 429

    otp = _new_otp()

    if pending is None:
        pending = PendingRegistration(
            name=name,
            email=email,
            password_hash=generate_password_hash(password),
            otp_hash=generate_password_hash(otp),
            expires_at=now + timedelta(minutes=OTP_EXPIRY_MINUTES),
            attempts=0,
            last_sent_at=now,
        )
        db.session.add(pending)
    else:
        pending.name = name
        pending.password_hash = generate_password_hash(password)
        pending.otp_hash = generate_password_hash(otp)
        pending.expires_at = now + timedelta(minutes=OTP_EXPIRY_MINUTES)
        pending.attempts = 0
        pending.last_sent_at = now

    try:
        db.session.commit()
    except IntegrityError:
        db.session.rollback()
        return jsonify({"error": "A registration is already being processed for this email."}), 409

    send_error = _send_or_report_otp(pending, otp)
    if send_error:
        return send_error

    return jsonify({
        "message": "A verification code has been sent to your email address.",
        "email": email,
        "expires_in_minutes": OTP_EXPIRY_MINUTES,
        "resend_after_seconds": OTP_RESEND_SECONDS,
    }), 200


# ==========================================
# VERIFY OTP - CREATE ACCOUNT
# ==========================================

@auth_bp.route("/verify-otp", methods=["POST"])
def verify_registration_otp():
    data = request.get_json(silent=True) or {}

    email = _normalise_email(data.get("email"))
    otp = str(data.get("otp") or "").strip()

    if not _valid_email(email):
        return jsonify({"error": "Please provide a valid email address."}), 400

    if not re.fullmatch(r"\d{6}", otp):
        return jsonify({"error": "Enter the six-digit verification code."}), 400

    if User.query.filter_by(email=email).first():
        pending = PendingRegistration.query.filter_by(email=email).first()
        if pending:
            db.session.delete(pending)
            db.session.commit()
        return jsonify({"error": "An account with this email already exists."}), 409

    pending = PendingRegistration.query.filter_by(email=email).first()
    if not pending:
        return jsonify({
            "error": "No pending registration was found. Please start registration again."
        }), 404

    now = datetime.utcnow()

    if pending.expires_at < now:
        db.session.delete(pending)
        db.session.commit()
        return jsonify({
            "error": "This verification code has expired. Please register again."
        }), 400

    if pending.attempts >= OTP_MAX_ATTEMPTS:
        return jsonify({
            "error": "Too many incorrect attempts. Please request a new verification code."
        }), 429

    if not check_password_hash(pending.otp_hash, otp):
        pending.attempts += 1
        db.session.commit()
        remaining = max(0, OTP_MAX_ATTEMPTS - pending.attempts)
        return jsonify({
            "error": f"Incorrect verification code. Attempts remaining: {remaining}."
        }), 400

    user = User(
        name=pending.name,
        email=pending.email,
        password=pending.password_hash,
    )

    # Welcome email is written to the existing transactional outbox.
    welcome_event = EmailOutbox(
        event_type="welcome_email",
        payload={
            "event_type": "welcome_email",
            "to": pending.email,
            "customer_name": pending.name,
        },
        status="pending",
        attempts=0,
    )

    try:
        db.session.add(user)
        db.session.add(welcome_event)
        db.session.delete(pending)
        db.session.commit()
    except IntegrityError:
        db.session.rollback()
        return jsonify({
            "error": "An account with this email may already exist. Please sign in."
        }), 409
    except Exception:
        db.session.rollback()
        return jsonify({
            "error": "We could not complete registration. Please try again."
        }), 500

    token = create_access_token(identity=str(user.id))

    return jsonify({
        "message": "Email verified and registration successful.",
        "user": user.to_dict(),
        "access_token": token,
    }), 201


# ==========================================
# RESEND OTP
# ==========================================

@auth_bp.route("/resend-otp", methods=["POST"])
def resend_registration_otp():
    data = request.get_json(silent=True) or {}
    email = _normalise_email(data.get("email"))

    if not _valid_email(email):
        return jsonify({"error": "Please provide a valid email address."}), 400

    if User.query.filter_by(email=email).first():
        return jsonify({"error": "This email is already registered. Please sign in."}), 409

    if not rabbitmq_enabled():
        return jsonify({
            "error": "Email verification is temporarily unavailable. Please try again later."
        }), 503

    pending = PendingRegistration.query.filter_by(email=email).first()
    if not pending:
        return jsonify({
            "error": "No pending registration was found. Please register again."
        }), 404

    now = datetime.utcnow()
    elapsed = (now - pending.last_sent_at).total_seconds()

    if elapsed < OTP_RESEND_SECONDS:
        wait_seconds = OTP_RESEND_SECONDS - int(elapsed)
        return jsonify({
            "error": f"Please wait {max(1, wait_seconds)} seconds before requesting another code."
        }), 429

    otp = _new_otp()
    pending.otp_hash = generate_password_hash(otp)
    pending.expires_at = now + timedelta(minutes=OTP_EXPIRY_MINUTES)
    pending.attempts = 0
    pending.last_sent_at = now
    db.session.commit()

    send_error = _send_or_report_otp(pending, otp)
    if send_error:
        return send_error

    return jsonify({
        "message": "A new verification code has been sent.",
        "expires_in_minutes": OTP_EXPIRY_MINUTES,
        "resend_after_seconds": OTP_RESEND_SECONDS,
    }), 200


# ==========================================
# LOGIN
# ==========================================

@auth_bp.route("/login", methods=["POST"])
def login():
    data = request.get_json(silent=True) or {}

    email = _normalise_email(data.get("email"))
    password = data.get("password") or ""

    user = User.query.filter_by(email=email).first()

    if not user or not user.check_password(password):
        return jsonify({"error": "Invalid email or password."}), 401

    token = create_access_token(identity=str(user.id))

    return jsonify({
        "message": "Login successful",
        "user": user.to_dict(),
        "access_token": token,
    }), 200


# ==========================================
# GET PROFILE
# ==========================================

@auth_bp.route("/me", methods=["GET"])
@jwt_required()
def get_profile():
    user = get_current_user()

    if not user:
        return jsonify({"error": "User not found"}), 404

    return jsonify({"user": user.to_dict()}), 200


# ==========================================
# UPDATE PROFILE NAME
# ==========================================

@auth_bp.route("/profile", methods=["PUT"])
@jwt_required()
def update_profile():
    user = get_current_user()

    if not user:
        return jsonify({"error": "User not found"}), 404

    data = request.get_json(silent=True) or {}
    name = (data.get("name") or "").strip()

    if not name:
        return jsonify({"error": "Name is required"}), 400

    user.name = name
    db.session.commit()

    return jsonify({
        "message": "Profile updated successfully",
        "user": user.to_dict(),
    }), 200


# ==========================================
# UPLOAD PROFILE PICTURE TO MYSQL
# ==========================================

@auth_bp.route("/profile-picture", methods=["POST"])
@jwt_required()
def upload_profile_picture():
    user = get_current_user()

    if not user:
        return jsonify({"error": "User not found"}), 404

    if "picture" not in request.files:
        return jsonify({"error": "Please select an image"}), 400

    file = request.files["picture"]

    if not file or not file.filename:
        return jsonify({"error": "No image selected"}), 400

    mimetype = (file.mimetype or "").lower()

    if mimetype not in ALLOWED_MIMETYPES:
        return jsonify({
            "error": "Only JPG, JPEG, PNG and WEBP images are allowed"
        }), 400

    file_bytes = file.read(MAX_IMAGE_SIZE + 1)

    if not file_bytes:
        return jsonify({"error": "The selected image is empty"}), 400

    if len(file_bytes) > MAX_IMAGE_SIZE:
        return jsonify({"error": "Image must be smaller than 800 KB"}), 400

    try:
        user.picture = file_bytes
        user.picture_mimetype = mimetype
        db.session.commit()
    except Exception:
        db.session.rollback()
        return jsonify({"error": "Unable to save profile picture"}), 500

    return jsonify({
        "message": "Profile picture saved in MySQL successfully",
        "user": user.to_dict(),
    }), 200


# ==========================================
# CHANGE PASSWORD
# ==========================================

@auth_bp.route("/change-password", methods=["POST"])
@jwt_required()
def change_password():
    user = get_current_user()

    if not user:
        return jsonify({"error": "User not found"}), 404

    data = request.get_json(silent=True) or {}
    current_password = data.get("current_password") or ""
    new_password = data.get("new_password") or ""

    if not current_password or not new_password:
        return jsonify({"error": "Please enter both passwords"}), 400

    if not user.check_password(current_password):
        return jsonify({"error": "Current password is incorrect"}), 400

    if len(new_password) < 8:
        return jsonify({
            "error": "New password must contain at least 8 characters"
        }), 400

    if current_password == new_password:
        return jsonify({
            "error": "New password must be different from current password"
        }), 400

    user.set_password(new_password)
    db.session.commit()

    return jsonify({"message": "Password changed successfully"}), 200
