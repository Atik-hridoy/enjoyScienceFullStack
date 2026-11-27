import json
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.exceptions import ValidationError
from .models import Backup


class BackupView(APIView):
    def get(self, request):
        b = Backup.objects.filter(user=request.user).first()
        return Response(
            {
                "snapshot": b.snapshot if b else None,
                "updated_at": b.updated_at if b else None,
            }
        )

    def put(self, request):
        s = request.data.get("snapshot")
        if not isinstance(s, dict) or s.get("schema_version") != 1:
            raise ValidationError("Unsupported backup format.")
        if len(json.dumps(s).encode()) > 2 * 1024 * 1024:
            raise ValidationError("Backup exceeds 2 MB.")
        for key in ["bookmarks", "notes", "reviews", "review_log"]:
            if not isinstance(s.get(key, []), list) or len(s.get(key, [])) > 10000:
                raise ValidationError("Invalid backup records.")
        b, _ = Backup.objects.update_or_create(
            user=request.user, defaults={"snapshot": s}
        )
        return Response({"message": "Backup saved.", "updated_at": b.updated_at})
