from django.contrib import admin
from .models import Book, Chapter, Lesson, Formula, Release, Supplement


@admin.register(Book)
class BookAdmin(admin.ModelAdmin):
    list_display = ["title", "level", "subject", "paper", "published"]
    list_filter = ["level", "subject", "published"]


@admin.register(Lesson)
class LessonAdmin(admin.ModelAdmin):
    list_display = ["title", "book", "chapter"]
    search_fields = ["title"]


admin.site.register([Chapter, Formula, Release, Supplement])
