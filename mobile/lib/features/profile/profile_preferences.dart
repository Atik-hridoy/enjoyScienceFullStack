part of 'profile_page.dart';

class _PreferencesCard extends StatelessWidget {
  const _PreferencesCard(this.settings);
  final SettingsService settings;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const LText('ভাষা'),
        const SizedBox(height: 10),
        Obx(
          () => SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'bn', label: Text('বাংলা')),
              ButtonSegment(value: 'en', label: Text('English')),
            ],
            selected: {settings.language.value},
            onSelectionChanged: (s) => settings.setLanguage(s.first),
          ),
        ),
        const SizedBox(height: 12),
        const LText(
          'অ্যাপের ভাষা বদলাবে। বইয়ের নোট মূল ভাষাতেই থাকবে।',
          style: TextStyle(fontSize: 12),
        ),
        const SizedBox(height: 18),
        Obx(
          () => SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const LText('অ্যানিমেশন কমাও'),
            subtitle: const LText('ফোনের accessibility setting-ও মেনে চলবে।'),
            value: settings.reduceMotion.value,
            onChanged: settings.setReduceMotion,
          ),
        ),
        const Divider(height: 30),
        const LText('তোমার স্তর'),
        const SizedBox(height: 12),
        Obx(
          () => SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'SSC', label: LText('SSC')),
              ButtonSegment(value: 'HSC', label: LText('HSC')),
            ],
            selected: {settings.level.value},
            onSelectionChanged: (s) => settings.setLevel(s.first),
          ),
        ),
        const SizedBox(height: 22),
        const LText('প্রতিদিনের লক্ষ্য'),
        const SizedBox(height: 8),
        Obx(
          () => Wrap(
            spacing: 8,
            children: [5, 10, 15]
                .map(
                  (n) => ChoiceChip(
                    label: LText('$n টি কার্ড'),
                    selected: settings.goal.value == n,
                    onSelected: (_) => settings.setGoal(n),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 22),
        const LText('অ্যাপের রঙ'),
        const SizedBox(height: 8),
        Obx(
          () => Wrap(
            spacing: 8,
            children:
                [(ThemeMode.system, 'ডিভাইস'), (ThemeMode.light, 'হালকা'), (ThemeMode.dark, 'গাঢ়')]
                    .map(
                      (v) => ChoiceChip(
                        label: LText(v.$2),
                        selected: settings.theme.value == v.$1,
                        onSelected: (_) => settings.setTheme(v.$1),
                      ),
                    )
                    .toList(),
          ),
        ),
      ],
    ),
  );
}
