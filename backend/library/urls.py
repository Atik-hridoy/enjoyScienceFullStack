from django.urls import path
from .views import (
    BooksView,
    ChaptersView,
    LessonsView,
    SearchView,
    FormulaView,
    SupplementView,
    ReleaseView,
    UpdatesView,
    DownloadView,
    LabView,
    ProblemsView,
)

urlpatterns = [
    path("books/", BooksView.as_view()),
    path("books/<slug:book_id>/chapters/", ChaptersView.as_view()),
    path("books/<slug:book_id>/lessons/", LessonsView.as_view()),
    path("books/<slug:book_id>/release/", ReleaseView.as_view()),
    path("books/<slug:book_id>/download/", DownloadView.as_view()),
    path("labs/<slug:chapter_id>/", LabView.as_view()),
    path("problems/<slug:chapter_id>/", ProblemsView.as_view()),
    path("search/", SearchView.as_view()),
    path("formulas/", FormulaView.as_view()),
    path("supplements/", SupplementView.as_view()),
    path("updates/", UpdatesView.as_view()),
]
