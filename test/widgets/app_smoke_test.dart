import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tariqak/app.dart';
import 'package:tariqak/core/di/injection_container.dart';
import 'package:tariqak/core/l10n/locale_cubit.dart';
import 'package:tariqak/core/router/app_routes.dart';
import 'package:tariqak/core/theme/theme_cubit.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    await initDependencies(prefs: await SharedPreferences.getInstance());
  });

  testWidgets('Role Selection renders in Arabic RTL Light Mode and switches to Dark EN', (tester) async {
    await tester.pumpWidget(const TariqakApp(initialLocation: AppRoutes.roleSelection));
    await tester.pumpAndSettle();

    expect(find.text('مرحباً بك في طريقك'), findsOneWidget);
    expect(find.text('أصحاب السيارات'), findsOneWidget);
    expect(find.text('مقدمو الخدمة والورش'), findsOneWidget);

    sl<ThemeCubit>().setDark(true);
    sl<LocaleCubit>().setLanguage('en');
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Tariqak'), findsOneWidget);
    expect(find.text('Car Owners'), findsOneWidget);

    // Reset defaults for remaining tests
    sl<ThemeCubit>().setDark(false);
    sl<LocaleCubit>().setLanguage('ar');
    await tester.pumpAndSettle();
  });

  testWidgets('Customer Home renders SOS card, services grid & 6-screen preview guard', (tester) async {
    await tester.pumpWidget(const TariqakApp(initialLocation: AppRoutes.customerHome));
    await tester.pumpAndSettle();

    expect(find.text('طوارئ وإنقاذ سريع 🚨'), findsOneWidget);
    expect(find.text('طلب ونش فوري ⚡'), findsOneWidget);
    expect(find.text('خدمات السيارات السريعة'), findsOneWidget);
    expect(find.text('TARIQAK20'), findsOneWidget);

    await tester.tap(find.text('طلب ونش فوري ⚡'));
    await tester.pump();
    expect(find.text('هذه الشاشة قيد التجهيز ضمن المرحلة القادمة للعرض الكامل'), findsOneWidget);
  });

  testWidgets('Booking Step 1 renders saved vehicles and plate badges', (tester) async {
    await tester.pumpWidget(const TariqakApp(initialLocation: AppRoutes.requestStep1));
    await tester.pumpAndSettle();

    expect(find.text('حدد سيارتك للخدمة'), findsOneWidget);
    expect(find.text('كيا سيراتو 2021'), findsOneWidget);
    expect(find.text('متابعة لتحديد الموقع'), findsOneWidget);
  });

  testWidgets('SOS Step 1 renders 6 breakdown cards and emergency numbers', (tester) async {
    await tester.pumpWidget(const TariqakApp(initialLocation: AppRoutes.sosStep1));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('طلب ونش إنقاذ فوري'), findsOneWidget);
    expect(find.text('مرور السويس (128)'), findsOneWidget);
    expect(find.text('النجدة (16000)'), findsOneWidget);
  });

  testWidgets('Provider Dashboard renders stats, emergency fuel filter and live requests', (tester) async {
    await tester.pumpWidget(const TariqakApp(initialLocation: AppRoutes.providerDashboard));
    await tester.pumpAndSettle();

    expect(find.text('لوحة تحكم مقدم الخدمة'), findsOneWidget);
    expect(find.text('طلبات حية باللحظة الفعلية'), findsOneWidget);
    expect(find.text('بنزين طوارئ ⛽'), findsOneWidget);
    expect(find.text('طوارئ بنزين — نفاد وقود (بنزين 92 • 10 لتر)'), findsOneWidget);
  });

  testWidgets('Provider Offer Screen renders emergency fuel cost breakdown', (tester) async {
    await tester.pumpWidget(TariqakApp(initialLocation: AppRoutes.providerRequest('#TQ-8853')));
    await tester.pumpAndSettle();

    expect(find.text('تفصيل تكلفة بنزين الطوارئ'), findsOneWidget);
    expect(find.text('تقديم عرض توصيل البنزين (120 ج.م توصيل)'), findsOneWidget);
  });
}
