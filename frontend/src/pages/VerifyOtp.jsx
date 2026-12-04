import React, { useState } from "react";
import { Link, useLocation, useNavigate, useSearchParams } from "react-router-dom";
import { useAuth } from "../context/AuthContext";

export default function VerifyOtp() {
  const [searchParams] = useSearchParams();
  const location = useLocation();
  const navigate = useNavigate();

  const email = (searchParams.get("email") || "").trim().toLowerCase();

  const [otp, setOtp] = useState("");
  const [error, setError] = useState(
    email ? "" : "Email does not exist. Please start registration again."
  );
  const [message, setMessage] = useState(location.state?.notice || "");
  const [loading, setLoading] = useState(false);
  const [resending, setResending] = useState(false);

  const {
    verifyRegistrationOtp,
    resendRegistrationOtp
  } = useAuth();

  async function submitOtp(event) {
    event.preventDefault();
    setError("");
    setMessage("");

    if (!email) {
      setError("Email does not exist. Please start registration again.");
      return;
    }

    if (!/^\d{6}$/.test(otp)) {
      setError("Enter the six-digit code from your email.");
      return;
    }

    setLoading(true);

    try {
      await verifyRegistrationOtp(email, otp);
      navigate("/home", { replace: true });
    } catch (err) {
      const errorMessage = err.message || "Code verification failed.";

      if (errorMessage.toLowerCase().includes("incorrect verification code")) {
        navigate(`/register?email=${encodeURIComponent(email)}`, {
          replace: true,
          state: {
            registrationError: "Incorrect OTP. Please enter your registration details and request a new verification code."
          }
        });
        return;
      }

      if (
        errorMessage.toLowerCase().includes("no pending registration") ||
        errorMessage.toLowerCase().includes("registration has expired") ||
        errorMessage.toLowerCase().includes("verification code has expired")
      ) {
        setError("Email does not exist or the registration has expired. Please register again.");
      } else {
        setError(errorMessage);
      }
    } finally {
      setLoading(false);
    }
  }

  async function resendOtp() {
    setError("");
    setMessage("");
    setResending(true);

    try {
      const result = await resendRegistrationOtp(email);
      setMessage(result.message || "A new verification code has been sent.");
      setOtp("");
    } catch (err) {
      const errorMessage = err.message || "Could not resend the verification code.";

      if (
        errorMessage.toLowerCase().includes("no pending registration") ||
        errorMessage.toLowerCase().includes("registration was found")
      ) {
        setError("Email does not exist. Please register again.");
      } else {
        setError(errorMessage);
      }
    } finally {
      setResending(false);
    }
  }

  return (
    <div className="container py-5">
      <div className="form-panel mx-auto">
        <span className="eyebrow">EMAIL VERIFICATION</span>

        <h1 className="section-title mt-2">Verify your email</h1>
        <p className="text-muted mb-4">
          {email
            ? `Enter the six-digit verification code sent to ${email}.`
            : "A valid registration email is required to verify your account."}
        </p>

        {error && (
          <div className="alert alert-danger" role="alert">
            {error}
          </div>
        )}

        {message && (
          <div className="alert alert-info" role="status">
            {message}
          </div>
        )}

        {email && (
          <form onSubmit={submitOtp}>
            <label className="form-label" htmlFor="registration-otp">
              Verification code
            </label>
            <input
              id="registration-otp"
              className="form-control form-control-lg text-center mb-3"
              type="text"
              inputMode="numeric"
              autoComplete="one-time-code"
              maxLength="6"
              pattern="[0-9]{6}"
              placeholder="000000"
              required
              value={otp}
              onChange={(event) =>
                setOtp(event.target.value.replace(/\D/g, "").slice(0, 6))
              }
            />

            <button
              className="btn btn-dark btn-lg w-100"
              type="submit"
              disabled={loading || otp.length !== 6}
            >
              {loading ? "Verifying..." : "Verify and create account"}
            </button>

            <button
              className="btn btn-outline-dark w-100 mt-3"
              type="button"
              onClick={resendOtp}
              disabled={resending || loading}
            >
              {resending ? "Sending..." : "Resend verification code"}
            </button>
          </form>
        )}

        <p className="small text-center mt-4 mb-0">
          <Link className="text-link" to="/register">Back to create account</Link>
          {" · "}
          <Link className="text-link" to="/login">Sign in</Link>
        </p>
      </div>
    </div>
  );
}
