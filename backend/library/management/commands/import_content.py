import hashlib, json, os, shutil, zipfile
from pathlib import Path
from django.conf import settings
from django.core.management.base import BaseCommand, CommandError
from django.db import transaction
from django.utils import timezone
from library.models import Book, Chapter, Lesson, Formula, Supplement, Release


def digest(path):
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def check_pack(path, bid):
    with zipfile.ZipFile(path) as z:
        if sum(i.file_size for i in z.infolist()) > 512 * 1024 * 1024:
            raise CommandError("Package exceeds extracted size limit")
        for i in z.infolist():
            if (
                i.filename.startswith("/")
                or ".." in Path(i.filename).parts
                or "\\" in i.filename
            ):
                raise CommandError("Unsafe ZIP path")
            if (i.external_attr >> 16) & 0o170000 == 0o120000:
                raise CommandError("ZIP symlinks are unsupported")
        data = json.loads(z.read(f"Revision_Content/bookpacks/{bid}/book.json"))
        if data["book"]["id"] != bid or data["schema_version"] != "3.0.0":
            raise CommandError("Package identity/schema mismatch")


class Command(BaseCommand):
    help = (
        "Import the prepared v3 content and optionally publish per-book ZIP downloads."
    )

    def add_arguments(self, parser):
        parser.add_argument(
            "--root", default=str(settings.BASE_DIR.parent / "content/Revision_Content")
        )
        parser.add_argument(
            "--packs", default=str(settings.BASE_DIR.parent / "content/packs")
        )
        parser.add_argument("--content-version", default="2026.11.23.1")

    def handle(self, *args, **opts):
        root = Path(opts["root"])
        packs = Path(opts["packs"])
        if not (root / "catalog.json").is_file():
            raise CommandError("Content root must contain catalog.json")
        documents = [
            json.loads(p.read_text()) for p in sorted((root / "books").glob("*.json"))
        ]
        if not documents:
            raise CommandError("No books found")
        for d in documents:
            if d.get("schema_version") != "3.0.0":
                raise CommandError("Unsupported schema")
            bid = d["book"]["id"]
            package = packs / (bid + ".zip")
            if package.exists():
                check_pack(package, bid)
        count = 0
        with transaction.atomic():
            for d in documents:
                bk = d["book"]
                bid = bk["id"]
                b, _ = Book.objects.update_or_create(
                    id=bid,
                    defaults={
                        "title": bk["title"],
                        "level": bk["level"],
                        "subject": bk["subject"],
                        "paper": bk.get("paper"),
                        "data": bk,
                    },
                )
                guides = {g["chapter_id"]: g for g in d["chapter_guides"]}
                for i, ch in enumerate(d["chapters"]):
                    Chapter.objects.update_or_create(
                        id=ch["chapter_id"],
                        defaults={
                            "book": b,
                            "title": ch["title"],
                            "sort_order": i,
                            "data": dict(ch, guide=guides.get(ch["chapter_id"])),
                        },
                    )
                ids = []
                for i, e in enumerate(d["lessons"]):
                    ids.append(e["lesson_id"])
                    count += 1
                    Lesson.objects.update_or_create(
                        id=e["lesson_id"],
                        defaults={
                            "book": b,
                            "chapter_id": e["chapter_id"],
                            "title": e["title"],
                            "sort_order": i,
                            "data": e,
                        },
                    )
                b.lessons.exclude(id__in=ids).delete()
                package = packs / (bid + ".zip")
                if package.exists():
                    target = settings.MEDIA_ROOT / "packs" / (bid + ".zip")
                    target.parent.mkdir(parents=True, exist_ok=True)
                    if package.resolve() != target.resolve():
                        temp = target.with_suffix(".tmp")
                        shutil.copyfile(package, temp)
                        os.replace(temp, target)
                    Release.objects.update_or_create(
                        book=b,
                        defaults={
                            "content_version": opts["content_version"],
                            "schema_version": "3.0.0",
                            "package": "packs/" + target.name,
                            "sha256": digest(target),
                            "bytes": target.stat().st_size,
                        },
                    )
            for f in json.loads((root / "formula_atlas.json").read_text())["formulas"]:
                Formula.objects.update_or_create(
                    id=f["formula_id"], defaults={"title": f["title"], "data": f}
                )
            for s in json.loads((root / "supplements.json").read_text()):
                Supplement.objects.update_or_create(id=s["id"], defaults={"data": s})
            final_dir = settings.BASE_DIR.parent / "content_final"
            if final_dir.is_dir():
                for fp in sorted(final_dir.glob("*.json")):
                    fd = json.loads(fp.read_text(encoding="utf-8"))
                    bid = fd.get("book_id")
                    b = Book.objects.filter(pk=bid).first() if bid else None
                    if b:
                        dest = settings.MEDIA_ROOT / "final_content" / fp.name
                        dest.parent.mkdir(parents=True, exist_ok=True)
                        if fp.resolve() != dest.resolve():
                            shutil.copyfile(fp, dest)
                        b.data["final_enhanced"] = {
                            "file": f"final_content/{fp.name}",
                            "chapters": fd.get("total_chapters", len(fd.get("chapters", []))),
                            "lessons": fd.get("total_lessons", 0),
                            "bytes": dest.stat().st_size,
                            "uploaded_at": timezone.now().isoformat(),
                        }
                        b.save(update_fields=["data"])
        self.stdout.write(
            self.style.SUCCESS(
                f"Imported {len(documents)} books and {count} lessons; {Release.objects.count()} downloadable releases."
            )
        )
