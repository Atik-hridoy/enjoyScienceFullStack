import json
from django.contrib import admin
from django.utils.html import format_html
from .models import Book, Chapter, Lesson, Formula, Release, Supplement


@admin.register(Book)
class BookAdmin(admin.ModelAdmin):
    list_display = ["title", "level", "subject", "paper", "published", "final_enhanced_status"]
    list_filter = ["level", "subject", "published"]
    readonly_fields = ["final_enhanced_preview"]

    @admin.display(description="Final Enhanced JSON")
    def final_enhanced_status(self, obj):
        fe = (obj.data or {}).get("final_enhanced")
        if not fe:
            return "—"
        return f"{fe.get('chapters', 0)} ch · {fe.get('lessons', 0)} lessons"

    @admin.display(description="Uploaded Final Enhanced Details")
    def final_enhanced_preview(self, obj):
        fe = (obj.data or {}).get("final_enhanced")
        if not fe:
            return "No final enhanced JSON attached."
        return format_html("<pre>{}</pre>", json.dumps(fe, ensure_ascii=False, indent=2))


@admin.register(Lesson)
class LessonAdmin(admin.ModelAdmin):
    list_display = ["title", "book", "chapter"]
    search_fields = ["title"]


admin.site.register([Chapter, Formula, Release, Supplement])
