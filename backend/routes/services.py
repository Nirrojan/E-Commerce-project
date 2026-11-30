
from flask import Blueprint, jsonify

from models import Service
from cache_service import get_json, set_json, namespace_version

services_bp = Blueprint("services", __name__)

CACHE_TTL_SECONDS = 300


@services_bp.get("/")
def get_services():
    version = namespace_version("services")
    key = f"catalog:services:{version}:list"

    cached = get_json(key)

    if cached is not None:
        return jsonify({
            "status": "success",
            "services": cached
        })

    services = (
        Service.query
        .filter_by(is_active=True)
        .order_by(Service.id.asc())
        .all()
    )

    result = [
        service.to_dict()
        for service in services
    ]

    set_json(
        key,
        result,
        ttl=CACHE_TTL_SECONDS
    )

    return jsonify({
        "status": "success",
        "services": result
    })


@services_bp.get("/<int:service_id>")
def get_service(service_id):
    version = namespace_version("services")
    key = f"catalog:services:{version}:detail:{service_id}"

    cached = get_json(key)

    if cached is not None:
        return jsonify({
            "status": "success",
            "service": cached
        })

    service = Service.query.filter_by(
        id=service_id,
        is_active=True
    ).first()

    if not service:
        return jsonify({
            "status": "error",
            "message": "Service not found"
        }), 404

    result = service.to_dict()

    set_json(
        key,
        result,
        ttl=CACHE_TTL_SECONDS
    )

    return jsonify({
        "status": "success",
        "service": result
    })
