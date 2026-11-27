from django.db import models


class Book(models.Model):
    id = models.SlugField(primary_key=True, max_length=120)
    title = models.CharField(max_length=200)
    level = models.CharField(max_length=3)
    subject = models.CharField(max_length=40)
    paper = models.PositiveSmallIntegerField(null=True, blank=True)
    data = models.JSONField(default=dict)
    published = models.BooleanField(default=True)

    def __str__(self):
        return self.title


class Chapter(models.Model):
    id = models.SlugField(primary_key=True, max_length=160)
    book = models.ForeignKey(Book, on_delete=models.CASCADE, related_name="chapters")
    title = models.CharField(max_length=250)
    sort_order = models.PositiveIntegerField(default=0)
    data = models.JSONField(default=dict)


class Lesson(models.Model):
    id = models.SlugField(primary_key=True, max_length=200)
    book = models.ForeignKey(Book, on_delete=models.CASCADE, related_name="lessons")
    chapter = models.ForeignKey(
        Chapter, on_delete=models.CASCADE, related_name="lessons"
    )
    title = models.CharField(max_length=300)
    sort_order = models.PositiveIntegerField(default=0)
    data = models.JSONField(default=dict)


class Formula(models.Model):
    id = models.SlugField(primary_key=True, max_length=120)
    title = models.CharField(max_length=200)
    data = models.JSONField(default=dict)


class Supplement(models.Model):
    id = models.SlugField(primary_key=True, max_length=120)
    data = models.JSONField(default=dict)


class Release(models.Model):
    book = models.OneToOneField(Book, on_delete=models.CASCADE, related_name="release")
    content_version = models.CharField(max_length=30, default="2026.11.23.1")
    schema_version = models.CharField(max_length=20, default="3.0.0")
    package = models.FileField(upload_to="packs/")
    sha256 = models.CharField(max_length=64)
    bytes = models.PositiveBigIntegerField()
    published_at = models.DateTimeField(auto_now=True)
