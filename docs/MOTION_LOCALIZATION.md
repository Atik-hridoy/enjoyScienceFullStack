# Motion and localization — Sutro 1.2

The offline interface supports Bangla and English. Language persists in device preferences and changes reactively without a hot restart. Source textbook content remains in Bangla; the English reader makes this explicit. All 145 distinct chapter names have English navigation labels. A local science-keyword glossary searches the actual Bangla revision index; it does not translate textbooks or send data to a translation service.

- core/localization.dart and core/l10n/: interface copy, parameterized messages, chapter labels.
- widgets/localized_text.dart: shared localized text and font fallback.
- widgets/language_menu.dart and profile preferences: language controls.
- core/settings_service.dart: persistent language, reduced motion and last-opened topic.
- widgets/motion/tab_motion.dart: 320 ms fade/translation preserving all tab states.
- app/page_motion.dart: short route transition; shared book covers use Flutter Hero.
- widgets/motion/staggered_column.dart: one controller for the first four book rows.
- widgets/motion/press_feedback.dart: 130 ms press feedback.
- widgets/motion/answer_transition.dart: answer fade and height change.

Decorative motion respects MediaQuery.disableAnimations and the app preference. Controllers are disposed and inactive tabs use TickerMode, HeroMode, pointer and semantic gating. There are no infinite decorative animations.

The production application ID remains co.innovationark.sutro. Only the explicit sutroPreview Gradle flag applies the .preview suffix and retained preview signing key to the optimized release preview. Production release signing still requires the owner's release key. No secrets are included in the source archives.

The motion demo is a deterministic recording of Flutter-rendered frames, not a real-device performance measurement. The backend and content schema are unchanged.
