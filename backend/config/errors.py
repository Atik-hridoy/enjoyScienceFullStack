from rest_framework.views import exception_handler
from rest_framework.response import Response


def handler(exc, context):
    response = exception_handler(exc, context)
    if response is not None:
        data = response.data
        message = data.get("detail") if isinstance(data, dict) else None
        if not message and isinstance(data, dict):
            first = next(iter(data.values()), "Request failed")
            message = first[0] if isinstance(first, list) else first
        response.data = {"message": str(message or "Request failed"), "errors": data}
    return response
