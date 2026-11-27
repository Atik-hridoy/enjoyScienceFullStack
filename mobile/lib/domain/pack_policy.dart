import 'package:path/path.dart' as p;

String safePackPath(String name, String bookId) {
  final prefix = 'Revision_Content/bookpacks/$bookId/';
  if (!name.startsWith(prefix) ||
      name.contains('\\') ||
      name.contains('\u0000') ||
      p.posix.isAbsolute(name) ||
      p.posix.split(name).contains('..')) {
    throw const FormatException('Unsafe book package path');
  }
  final relative = name.substring(prefix.length);
  if (relative.isEmpty || p.posix.normalize(relative) != relative) {
    throw const FormatException('Invalid package path');
  }
  return relative;
}
