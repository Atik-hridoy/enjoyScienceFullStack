import json
from pathlib import Path
from django.conf import settings
from django.db.models import Q
from django.http import FileResponse, Http404
from rest_framework.views import APIView
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from .models import Book, Lesson, Formula, Supplement, Release


def release_json(r, request):
    return {
        "book_id": r.book_id,
        "content_version": r.content_version,
        "schema_version": r.schema_version,
        "sha256": r.sha256,
        "bytes": r.bytes,
        "url": request.build_absolute_uri(f"/api/v1/books/{r.book_id}/download/"),
        "published_at": r.published_at.isoformat(),
    }


class PublicView(APIView):
    permission_classes = [AllowAny]


class BooksView(PublicView):
    def get(self, request):
        return Response(
            [
                dict(
                    {k:v for k,v in b.data.items() if k not in ["drive_url","drive_file_id"]},
                    id=b.id,
                    title=b.title,
                    lessons=b.lessons.count(),
                    chapters=b.chapters.count(),
                )
                for b in Book.objects.filter(published=True).order_by(
                    "level", "subject", "paper"
                )
            ]
        )


class ChaptersView(PublicView):
    def get(self, request, book_id):
        b = Book.objects.filter(pk=book_id, published=True).first()
        if not b:
            raise Http404
        return Response([c.data for c in b.chapters.order_by("sort_order")])


class LessonsView(PublicView):
    def get(self, request, book_id):
        qs = Lesson.objects.filter(book_id=book_id, book__published=True)
        if request.query_params.get("chapter"):
            qs = qs.filter(chapter_id=request.query_params["chapter"])
        return Response([e.data for e in qs.order_by("sort_order")])


class SearchView(PublicView):
    def get(self, request):
        q = request.query_params.get("q", "").strip()[:150]
        if len(q) < 2:
            return Response([])
        return Response(
            [
                e.data
                for e in Lesson.objects.filter(book__published=True).filter(
                    Q(title__icontains=q) | Q(data__overview__icontains=q)
                )[:60]
            ]
        )


class FormulaView(PublicView):
    def get(self, request):
        return Response([f.data for f in Formula.objects.all()])


class SupplementView(PublicView):
    def get(self, request):
        return Response([s.data for s in Supplement.objects.all()])


class ReleaseView(PublicView):
    def get(self, request, book_id):
        r = Release.objects.filter(book_id=book_id, book__published=True).first()
        if not r:
            return Response(
                {"message": "This book package is not published yet."}, status=404
            )
        return Response(release_json(r, request))


class UpdatesView(PublicView):
    def get(self, request):
        return Response(
            [
                release_json(r, request)
                for r in Release.objects.filter(book__published=True)
            ]
        )


class DownloadView(PublicView):
    def get(self, request, book_id):
        r = Release.objects.filter(book_id=book_id, book__published=True).first()
        if not r or not r.package or not r.package.storage.exists(r.package.name):
            raise Http404
        response = FileResponse(
            r.package.open("rb"), as_attachment=True, filename=book_id + ".zip"
        )
        response["ETag"] = '"' + r.sha256 + '"'
        response["X-Content-SHA256"] = r.sha256
        return response


class LabView(PublicView):
    def get(self, request, chapter_id):
        safe_id = Path(chapter_id).name
        lab_file = settings.MEDIA_ROOT / "labs" / f"{safe_id}.json"
        if not lab_file.is_file():
            return Response({"message": "Lab spec not available for this chapter."}, status=404)
        spec = json.loads(lab_file.read_text(encoding="utf-8"))
        lesson_param = request.query_params.get("lesson")
        if lesson_param:
            try:
                lid = int(lesson_param)
            except ValueError:
                lid = None
            if lid is not None:
                specs = spec.get("rive_specs", [])
                match = next(
                    (
                        s
                        for s in specs
                        if s.get("lesson_id") == lid
                        or str(s.get("lesson_id", "")).endswith(f"_{lid}")
                    ),
                    specs[lid - 1] if 1 <= lid <= len(specs) else None,
                )
                if match:
                    return Response(
                        {
                            "subject": spec.get("subject"),
                            "chapter": spec.get("chapter") or spec.get("chapter_title"),
                            "spec": match,
                        }
                    )
        return Response(spec)


class ProblemsView(PublicView):
    def get(self, request, chapter_id):
        safe_id = Path(chapter_id).name
        prob_file = settings.MEDIA_ROOT / "problems" / f"{safe_id}.json"
        if not prob_file.is_file():
            return Response({"message": "Problems not available for this chapter."}, status=404)
        doc = json.loads(prob_file.read_text(encoding="utf-8"))
        lesson_param = request.query_params.get("lesson")
        if lesson_param:
            try:
                lid = int(lesson_param)
            except ValueError:
                lid = None
            if lid is not None:
                lessons = doc.get("lessons", [])
                match = next(
                    (l for l in lessons if str(l.get("lesson_id", "")).endswith(f"_{lid}")),
                    lessons[lid - 1] if 1 <= lid <= len(lessons) else None,
                )
                if match:
                    return Response({"chapter_id": doc.get("chapter_id"), "chapter_title": doc.get("chapter_title"), "lesson": match})
        return Response(doc)
