class AppRoutes {
  AppRoutes._();

  static const splash = '/splash';
  static const roleSelection = '/role-selection';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const otp = '/otp';

  // Customer Shell Tabs
  static const customerHome = '/customer/home';
  static const customerOrders = '/customer/orders';
  static const customerDirectory = '/customer/directory';
  static const customerNotifications = '/customer/notifications';
  static const customerProfile = '/customer/profile';

  // Customer Flows
  static String serviceCategory(String categoryId) => '/services/$categoryId';
  static const requestStep1 = '/request/step1';
  static const requestStep2 = '/request/step2';
  static const requestStep3 = '/request/step3';
  static const requestStep4 = '/request/step4';

  static String offersRadar(String orderId) => '/offers/radar/${Uri.encodeComponent(orderId)}';
  static String offersList(String orderId) => '/offers/list/${Uri.encodeComponent(orderId)}';
  static String offersNegotiate(String orderId, String offerId) =>
      '/offers/negotiate/${Uri.encodeComponent(orderId)}/${Uri.encodeComponent(offerId)}';
  static String offersAccepted(String orderId) => '/offers/accepted/${Uri.encodeComponent(orderId)}';

  static String orderTrack(String orderId) => '/order/${Uri.encodeComponent(orderId)}/track';
  static String orderPayment(String orderId) => '/order/${Uri.encodeComponent(orderId)}/payment';
  static String orderRate(String orderId) => '/order/${Uri.encodeComponent(orderId)}/rate';
  static String orderInvoice(String orderId) => '/order/${Uri.encodeComponent(orderId)}/invoice';

  static const sosStep1 = '/sos/step1';
  static const sosStep2 = '/sos/step2';
  static const sosActive = '/sos/active';
  static const vehicles = '/vehicles';

  // Provider Flows & Shell
  static const providerRegister = '/provider/register';
  static const providerReviewStatus = '/provider/review-status';
  static const providerDashboard = '/provider/dashboard';
  static const providerJobs = '/provider/jobs';
  static const providerServices = '/provider/services';
  static const providerReviews = '/provider/reviews';
  static const providerAccount = '/provider/account';
  static String providerRequest(String requestId) =>
      '/provider/request/${Uri.encodeComponent(requestId)}';
}
