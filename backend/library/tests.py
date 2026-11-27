import json, tempfile, zipfile
from pathlib import Path
from django.core.management import call_command
from django.test import override_settings
from rest_framework.test import APITestCase
from library.models import Book, Release, Lesson
from accounts.models import User


class ContentTests(APITestCase):
    def test_real_seed_import_is_idempotent_and_offline_contract_matches(self):
        root = Path(__file__).resolve().parents[2] / "content/Revision_Content"
        if not root.exists():
            self.skipTest("Full content seed not supplied")
        call_command(
            "import_content", root=str(root), packs="/does-not-exist", verbosity=0
        )
        call_command(
            "import_content", root=str(root), packs="/does-not-exist", verbosity=0
        )
        self.assertEqual(Book.objects.count(), 13)
        self.assertEqual(Lesson.objects.count(), 981)
        self.assertEqual(len(self.client.get("/api/v1/formulas/").json()), 187)
        result = self.client.get("/api/v1/search/", {"q": "ভেক্টর"})
        self.assertTrue(result.json())
        self.assertEqual(
            self.client.get("/api/v1/books/not-a-book/release/").status_code, 404
        )

    def test_unpublished_download_blocked(self):
        b = Book.objects.create(id="private", title="Private", published=False)
        Release.objects.create(book=b, package="missing.zip", bytes=1, sha256="0" * 64)
        self.assertEqual(
            self.client.get("/api/v1/books/private/download/").status_code, 404
        )
        self.assertEqual(
            self.client.get("/api/v1/books/private/release/").status_code, 404
        )


class BackupTests(APITestCase):
    def test_backups_are_isolated(self):
        a = User.objects.create_user(
            "a@example.com", "Strong-pass-35!", name="A", email_verified=True
        )
        b = User.objects.create_user(
            "b@example.com", "Strong-pass-35!", name="B", email_verified=True
        )
        self.client.force_authenticate(a)
        snap = {
            "schema_version": 1,
            "bookmarks": [],
            "notes": [{"id": "mine"}],
            "reviews": [],
            "review_log": [],
        }
        self.assertEqual(
            self.client.put(
                "/api/v1/backup/", {"snapshot": snap}, format="json"
            ).status_code,
            200,
        )
        self.client.force_authenticate(b)
        self.assertIsNone(self.client.get("/api/v1/backup/").json()["snapshot"])
        self.client.force_authenticate(None)
        self.assertEqual(self.client.get("/api/v1/backup/").status_code, 401)
