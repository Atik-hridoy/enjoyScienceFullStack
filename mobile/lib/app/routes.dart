import 'package:get/get.dart';

import '../features/boot/boot_controller.dart';
import '../features/boot/splash_page.dart';
import '../features/onboarding/onboarding_controller.dart';
import '../features/onboarding/onboarding_page.dart';
import '../features/auth/auth_controller.dart';
import '../features/auth/auth_page.dart';
import '../features/auth/welcome_page.dart';
import '../features/home/main_shell.dart';
import '../features/library/book_controller.dart';
import '../features/library/book_page.dart';
import '../features/library/downloads_controller.dart';
import '../features/library/downloads_page.dart';
import '../features/library/formulas_page.dart';
import '../features/library/formulas_controller.dart';
import '../features/library/topics_page.dart';
import '../features/reader/reader_controller.dart';
import '../features/reader/reader_page.dart';
import '../features/reader/pdf_page.dart';
import '../features/revision/session_controller.dart';
import '../features/revision/session_page.dart';
import '../features/profile/edit_profile_page.dart';
import 'bindings.dart';

final appPages = <GetPage<dynamic>>[
  GetPage(
    name: '/splash',
    page: () => const SplashPage(),
    binding: BindingsBuilder(() {
      Get.put(BootController());
    }),
  ),
  GetPage(
    name: '/onboarding',
    page: () => const OnboardingPage(),
    binding: BindingsBuilder(() {
      Get.put(OnboardingController());
    }),
  ),
  GetPage(name: '/welcome', page: () => const WelcomePage()),
  for (final mode in ['login', 'register', 'forgot', 'verify'])
    GetPage(
      name: '/$mode',
      page: () => AuthPage(mode),
      binding: BindingsBuilder(() => Get.lazyPut(() => AuthController(mode), tag: mode)),
    ),
  GetPage(name: '/home', page: () => const MainShell(), binding: HomeBindings()),
  GetPage(
    name: '/book',
    page: () => const BookPage(),
    binding: BindingsBuilder(() {
      Get.put(BookController());
    }),
  ),
  GetPage(
    name: '/reader',
    page: () => const ReaderPage(),
    binding: BindingsBuilder(() {
      Get.put(ReaderController());
    }),
  ),
  GetPage(name: '/pdf', page: () => const PdfPage()),
  GetPage(
    name: '/formulas',
    page: () => const FormulasPage(),
    binding: BindingsBuilder(() {
      Get.put(FormulasController());
    }),
  ),
  GetPage(name: '/saved', page: () => const TopicsPage(saved: true)),
  GetPage(name: '/topics', page: () => const TopicsPage()),
  GetPage(
    name: '/downloads',
    page: () => const DownloadsPage(),
    binding: BindingsBuilder(() {
      Get.put(DownloadsController());
    }),
  ),
  GetPage(
    name: '/session',
    page: () => const SessionPage(),
    binding: BindingsBuilder(() {
      Get.put(SessionController());
    }),
  ),
  GetPage(name: '/edit-profile', page: () => const EditProfilePage()),
];
