part of 'profile_page.dart';

extension _ProfileDialogs on ProfilePage {
  Future<void> _confirm(
    BuildContext context,
    String title,
    String text,
    Future<void> Function() action,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: LText(title),
        content: LText(text),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const LText('এখন নয়')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const LText('চালিয়ে যাও')),
        ],
      ),
    );
    if (ok == true) {
      await action();
    }
  }

  Future<void> _delete(BuildContext context) async {
    final password = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const LText('অ্যাকাউন্ট মুছে দেবে?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const LText(
              'অ্যাকাউন্ট, অনলাইন ব্যাকআপ ও ফোনের ব্যক্তিগত নোট/অগ্রগতি মুছে যাবে। বইগুলো থাকবে। পাসওয়ার্ড দিয়ে নিশ্চিত করো।',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: password,
              obscureText: true,
              decoration: InputDecoration(labelText: tr('পাসওয়ার্ড')),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const LText('বাতিল')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const LText('মুছে দাও')),
        ],
      ),
    );
    final value = password.text;
    password.dispose();
    if (ok == true) {
      await controller.delete(value);
    }
  }
}
