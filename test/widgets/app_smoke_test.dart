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

  testWidgets('Customer Home renders SOS card, services grid & preview guard', (tester) async {
    await tester.pumpWidget(const TariqakApp(initialLocation: AppRoutes.customerHome));
    await tester.pumpAndSettle();

    expect(find.text('طوارئ وإنقاذ سريع 🚨'), findsOneWidget);
    expect(find.text('طلب ونش فوري ⚡'), findsOneWidget);
    expect(find.text('خدمات السيارات السريعة'), findsOneWidget);
    expect(find.text('TARIQAK20'), findsOneWidget);
    expect(find.text('متابعة رحلة طلب الخدمة (07 ← 12)'), findsOneWidget);

    await tester.tap(find.text('طلب ونش فوري ⚡'));
    await tester.pump();
    expect(find.text('هذه الشاشة قيد التجهيز ضمن المرحلة القادمة للعرض الكامل'), findsOneWidget);
  });

  testWidgets('First 12 preview navigates end-to-end across screens 06 to 12', (tester) async {
    await tester.pumpWidget(const TariqakApp(initialLocation: AppRoutes.customerHome));
    await tester.pumpAndSettle();

    // 06 -> 07 (Location)
    final allSvc = find.text('كل الخدمات');
    await tester.ensureVisible(allSvc);
    await tester.tap(allSvc);
    await tester.pumpAndSettle();
    expect(find.text('تحديد الموقع'), findsOneWidget);

    // 07 -> 08 (Review)
    final confirmLoc = find.text('تأكيد الموقع ومتابعة');
    await tester.ensureVisible(confirmLoc);
    await tester.tap(confirmLoc);
    await tester.pumpAndSettle();
    expect(find.text('مراجعة وتأكيد الطلب'), findsOneWidget);

    // 08 -> 09 (Radar — has repeating pulse animation, so pump with duration)
    final broadcast = find.text('إرسال طلب الخدمة واستقبال العروض 🚀');
    await tester.ensureVisible(broadcast);
    await tester.tap(broadcast);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('رادار البحث واستقبال العروض'), findsOneWidget);

    // 09 -> 10 (Offers List)
    final compare = find.textContaining('عرض كل العروض والمقارنة');
    await tester.ensureVisible(compare);
    await tester.tap(compare);
    await tester.pumpAndSettle();
    expect(find.text('العروض المقدمة لطلبك'), findsOneWidget);

    // Guard check: Negotiate button (outside 01-12) shows preview SnackBar
    final negotiate = find.text('تفاوض على السعر').first;
    await tester.ensureVisible(negotiate);
    await tester.tap(negotiate);
    await tester.pump();
    expect(find.text('هذه الشاشة قيد التجهيز ضمن المرحلة القادمة للعرض الكامل'), findsOneWidget);

    // 10 -> 11 (Live Tracking)
    final accept = find.text('قبول العرض').first;
    await tester.ensureVisible(accept);
    await tester.tap(accept);
    await tester.pumpAndSettle();
    expect(find.text('تتبع الطلب المباشر'), findsOneWidget);

    // Advance stage to reveal Payment CTA -> 12 (Payment)
    final nextStage = find.text('تحديث المرحلة (محاكاة وصول الفني)');
    await tester.ensureVisible(nextStage);
    await tester.tap(nextStage);
    await tester.pumpAndSettle();

    final toPayment = find.text('المتابعة لإتمام الدفع');
    await tester.ensureVisible(toPayment);
    await tester.tap(toPayment);
    await tester.pumpAndSettle();
    expect(find.text('إتمام الخدمة والدفع'), findsOneWidget);
    expect(find.text('تأكيد السداد وإنهاء العرض'), findsOneWidget);

    // Confirm Cash Payment shows completion dialog
    final confirmPay = find.text('تأكيد السداد وإنهاء العرض');
    await tester.ensureVisible(confirmPay);
    await tester.tap(confirmPay);
    await tester.pumpAndSettle();
    expect(find.text('تم تأكيد السداد بنجاح!'), findsOneWidget);

    // Return to 06 Home
    await tester.tap(find.text('العودة للرئيسية'));
    await tester.pumpAndSettle();
    expect(find.text('خدمات السيارات السريعة'), findsOneWidget);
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
