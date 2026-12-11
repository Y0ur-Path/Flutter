import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

class IncomingRequest extends Equatable {
  const IncomingRequest({
    required this.id,
    required this.titleAr,
    required this.categoryAr,
    required this.isEmergency,
    required this.timeAgoAr,
    required this.locationAr,
    required this.landmarkAr,
    required this.position,
    required this.vehicleName,
    required this.vehicleColor,
    required this.plateLetters,
    required this.plateNumbers,
    required this.distanceKm,
    required this.etaMinutes,
    required this.customerName,
    required this.customerRating,
    required this.customerReviews,
    required this.noteAr,
    required this.fairMin,
    required this.fairMax,
    required this.fairSuggested,
    this.isEmergencyFuel = false,
    this.fuelOctane,
    this.fuelLiters,
    this.fuelUnitPrice,
    this.customerCounterPrice,
    this.customerCounterMessage,
    this.offerSubmittedPrice,
    this.accepted = false,
  });

  final String id;
  final String titleAr;
  final String categoryAr;
  final bool isEmergency;
  final String timeAgoAr;
  final String locationAr;
  final String landmarkAr;
  final LatLng position;
  final String vehicleName;
  final String vehicleColor;
  final String plateLetters;
  final String plateNumbers;
  final double distanceKm;
  final int etaMinutes;
  final String customerName;
  final double customerRating;
  final int customerReviews;
  final String noteAr;
  final int fairMin;
  final int fairMax;
  final int fairSuggested;
  final bool isEmergencyFuel;
  final int? fuelOctane;
  final int? fuelLiters;
  final double? fuelUnitPrice;
  final int? customerCounterPrice;
  final String? customerCounterMessage;
  final int? offerSubmittedPrice;
  final bool accepted;

  int get estimatedFuelCost => ((fuelLiters ?? 0) * (fuelUnitPrice ?? 0)).round();

  IncomingRequest copyWith({int? offerSubmittedPrice, bool? accepted}) => IncomingRequest(
        id: id,
        titleAr: titleAr,
        categoryAr: categoryAr,
        isEmergency: isEmergency,
        timeAgoAr: timeAgoAr,
        locationAr: locationAr,
        landmarkAr: landmarkAr,
        position: position,
        vehicleName: vehicleName,
        vehicleColor: vehicleColor,
        plateLetters: plateLetters,
        plateNumbers: plateNumbers,
        distanceKm: distanceKm,
        etaMinutes: etaMinutes,
        customerName: customerName,
        customerRating: customerRating,
        customerReviews: customerReviews,
        noteAr: noteAr,
        fairMin: fairMin,
        fairMax: fairMax,
        fairSuggested: fairSuggested,
        isEmergencyFuel: isEmergencyFuel,
        fuelOctane: fuelOctane,
        fuelLiters: fuelLiters,
        fuelUnitPrice: fuelUnitPrice,
        customerCounterPrice: customerCounterPrice,
        customerCounterMessage: customerCounterMessage,
        offerSubmittedPrice: offerSubmittedPrice ?? this.offerSubmittedPrice,
        accepted: accepted ?? this.accepted,
      );

  @override
  List<Object?> get props => [id, isEmergencyFuel, fuelOctane, fuelLiters, offerSubmittedPrice, accepted];
}

class ProviderServicePrice extends Equatable {
  const ProviderServicePrice({
    required this.id,
    required this.titleAr,
    required this.subtitleAr,
    required this.price,
    this.enabled = true,
  });

  final String id;
  final String titleAr;
  final String subtitleAr;
  final int price;
  final bool enabled;

  ProviderServicePrice copyWith({int? price, bool? enabled}) => ProviderServicePrice(
        id: id,
        titleAr: titleAr,
        subtitleAr: subtitleAr,
        price: price ?? this.price,
        enabled: enabled ?? this.enabled,
      );

  @override
  List<Object?> get props => [id, price, enabled];
}

class ProviderJobItem extends Equatable {
  const ProviderJobItem({
    required this.id,
    required this.titleAr,
    required this.customerName,
    required this.districtAr,
    required this.amount,
    required this.statusAr,
    required this.completed,
  });
  final String id;
  final String titleAr;
  final String customerName;
  final String districtAr;
  final int amount;
  final String statusAr;
  final bool completed;

  @override
  List<Object?> get props => [id, statusAr, completed];
}

class ProviderReviewItem extends Equatable {
  const ProviderReviewItem({
    required this.customerName,
    required this.stars,
    required this.commentAr,
    required this.dateAr,
  });
  final String customerName;
  final int stars;
  final String commentAr;
  final String dateAr;

  @override
  List<Object?> get props => [customerName, stars, commentAr];
}

class ProviderState extends Equatable {
  const ProviderState({
    this.businessName = 'مركز كويك تاير الشروق',
    this.phone = '01023456789',
    this.address = 'مدينة الشروق - محور طريق السويس، الحي الثاني',
    this.isOnline = true,
    this.isApproved = false,
    this.coverageRadiusKm = 12,
    this.supportsOctane92 = true,
    this.supportsOctane95 = true,
    this.maxFuelLiters = 20,
    this.requestFilter = 'all',
    this.incomingCount = 15,
    this.completedToday = 6,
    this.netEarningsToday = 1450,
    this.uploadedLogo = true,
    this.uploadedCommercialReg = true,
    this.requests = const [],
    this.services = const [],
    this.jobs = const [],
    this.reviews = const [],
  });

  final String businessName;
  final String phone;
  final String address;
  final bool isOnline;
  final bool isApproved;
  final double coverageRadiusKm;
  final bool supportsOctane92;
  final bool supportsOctane95;
  final int maxFuelLiters;
  final String requestFilter;
  final int incomingCount;
  final int completedToday;
  final int netEarningsToday;
  final bool uploadedLogo;
  final bool uploadedCommercialReg;
  final List<IncomingRequest> requests;
  final List<ProviderServicePrice> services;
  final List<ProviderJobItem> jobs;
  final List<ProviderReviewItem> reviews;

  bool get emergencyFuelEnabled => services.any((s) => s.id == 's5' && s.enabled);

  List<IncomingRequest> get filteredRequests => switch (requestFilter) {
        'emergency' => requests.where((r) => r.isEmergency).toList(),
        'fuel' => requests.where((r) => r.isEmergencyFuel).toList(),
        _ => requests,
      };

  IncomingRequest? requestById(String id) {
    for (final r in requests) {
      if (r.id == id) return r;
    }
    return requests.isEmpty ? null : requests.first;
  }

  ProviderState copyWith({
    String? businessName,
    String? phone,
    String? address,
    bool? isOnline,
    bool? isApproved,
    double? coverageRadiusKm,
    bool? supportsOctane92,
    bool? supportsOctane95,
    int? maxFuelLiters,
    String? requestFilter,
    int? incomingCount,
    int? completedToday,
    int? netEarningsToday,
    bool? uploadedLogo,
    bool? uploadedCommercialReg,
    List<IncomingRequest>? requests,
    List<ProviderServicePrice>? services,
    List<ProviderJobItem>? jobs,
  }) =>
      ProviderState(
        businessName: businessName ?? this.businessName,
        phone: phone ?? this.phone,
        address: address ?? this.address,
        isOnline: isOnline ?? this.isOnline,
        isApproved: isApproved ?? this.isApproved,
        coverageRadiusKm: coverageRadiusKm ?? this.coverageRadiusKm,
        supportsOctane92: supportsOctane92 ?? this.supportsOctane92,
        supportsOctane95: supportsOctane95 ?? this.supportsOctane95,
        maxFuelLiters: maxFuelLiters ?? this.maxFuelLiters,
        requestFilter: requestFilter ?? this.requestFilter,
        incomingCount: incomingCount ?? this.incomingCount,
        completedToday: completedToday ?? this.completedToday,
        netEarningsToday: netEarningsToday ?? this.netEarningsToday,
        uploadedLogo: uploadedLogo ?? this.uploadedLogo,
        uploadedCommercialReg: uploadedCommercialReg ?? this.uploadedCommercialReg,
        requests: requests ?? this.requests,
        services: services ?? this.services,
        jobs: jobs ?? this.jobs,
        reviews: reviews,
      );

  @override
  List<Object?> get props => [
        businessName,
        phone,
        address,
        isOnline,
        isApproved,
        coverageRadiusKm,
        supportsOctane92,
        supportsOctane95,
        maxFuelLiters,
        requestFilter,
        incomingCount,
        completedToday,
        netEarningsToday,
        uploadedLogo,
        uploadedCommercialReg,
        requests,
        services,
        jobs,
      ];
}

typedef ProviderRequest = IncomingRequest;

class ProviderCubit extends Cubit<ProviderState> {
  ProviderCubit()
      : super(const ProviderState(
          requests: [
            IncomingRequest(
              id: '#TQ-8853',
              titleAr: 'طوارئ بنزين — نفاد وقود (بنزين 92 • 10 لتر)',
              categoryAr: 'بنزين طوارئ',
              isEmergency: true,
              isEmergencyFuel: true,
              fuelOctane: 92,
              fuelLiters: 10,
              fuelUnitPrice: 13.75,
              timeAgoAr: 'الآن',
              locationAr: 'طريق السويس - قبل بوابة الشروق 2',
              landmarkAr: 'الحارة الجانبية أمام محطة شيل أوت المغلقة للصيانة',
              position: LatLng(30.1075, 31.6310),
              vehicleName: 'تويوتا كورولا 2022',
              vehicleColor: 'أبيض لؤلؤي',
              plateLetters: 'ع م ر',
              plateNumbers: '6410',
              distanceKm: 1.9,
              etaMinutes: 7,
              customerName: 'عمرو خالد',
              customerRating: 4.9,
              customerReviews: 28,
              noteAr: 'نفد البنزين تماماً على طريق السويس وأحتاج 10 لتر بنزين 92 بجالون أمان.',
              fairMin: 100,
              fairMax: 160,
              fairSuggested: 120,
            ),
            IncomingRequest(
              id: '#TQ-8842',
              titleAr: 'إصلاح بنشر حاد - كاوتش خلفي',
              categoryAr: 'بنشر متنقل',
              isEmergency: false,
              timeAgoAr: 'منذ 3 دقائق',
              locationAr: 'مدينة الشروق - الحي الثاني',
              landmarkAr: 'أمام البوابة رقم 2 - كمبوند درة',
              position: LatLng(30.1190, 31.6160),
              vehicleName: 'كيا سيراتو 2021',
              vehicleColor: 'فضي ميتاليك',
              plateLetters: 'أ ب ج',
              plateNumbers: '1234',
              distanceKm: 1.8,
              etaMinutes: 4,
              customerName: 'أحمد عبد الرحمن',
              customerRating: 4.9,
              customerReviews: 34,
              noteAr: 'أنا واقف أمام البوابة 2 مباشرة ومحتاج التصليح في أسرع وقت ممكن.',
              fairMin: 110,
              fairMax: 130,
              fairSuggested: 120,
              customerCounterPrice: 100,
              customerCounterMessage: 'مكاني قريب جداً منك 5 دقائق',
            ),
            IncomingRequest(
              id: '#TQ-8849',
              titleAr: 'ونش إنقاذ سريع - عطل مفاجئ',
              categoryAr: 'طوارئ قصوى',
              isEmergency: true,
              timeAgoAr: 'منذ 3 دقائق',
              locationAr: 'طريق السويس - أمام مدخل الشروق 1',
              landmarkAr: 'الحارة اليمنى قبل الكارتة',
              position: LatLng(30.1100, 31.6250),
              vehicleName: 'هيونداي إلنترا',
              vehicleColor: 'أبيض',
              plateLetters: 'س ص ع',
              plateNumbers: '8765',
              distanceKm: 2.8,
              etaMinutes: 8,
              customerName: 'كريم منصور',
              customerRating: 4.8,
              customerReviews: 19,
              noteAr: 'السيارة توقفت تماماً في الحارة اليمنى والحرارة مرتفعة',
              fairMin: 250,
              fairMax: 350,
              fairSuggested: 300,
            ),
            IncomingRequest(
              id: '#TQ-8851',
              titleAr: 'شحن بطارية واختبار دينامو',
              categoryAr: 'شحن وبطاريات',
              isEmergency: false,
              timeAgoAr: 'منذ 11 دقيقة',
              locationAr: 'حي النادي - بجوار مول الجامعة',
              landmarkAr: 'بجوار بوابة الجامعة البريطانية',
              position: LatLng(30.1240, 31.6030),
              vehicleName: 'نيسان صني',
              vehicleColor: 'رمادي',
              plateLetters: 'ق ن د',
              plateNumbers: '3192',
              distanceKm: 3.5,
              etaMinutes: 11,
              customerName: 'سارة حسن',
              customerRating: 5.0,
              customerReviews: 12,
              noteAr: 'البطارية لا تستجيب نهائياً أمام مول الجامعة',
              fairMin: 80,
              fairMax: 120,
              fairSuggested: 100,
            ),
          ],
          services: [
            ProviderServicePrice(id: 's1', titleAr: 'كاوتش وبنشر متنقل', subtitleAr: 'تبديل، رقع داخلي ونفخ نيتروجين', price: 100),
            ProviderServicePrice(id: 's2', titleAr: 'ونش إنقاذ وسحب', subtitleAr: 'هيدروليك أرضي، سيارات وصالون', price: 280),
            ProviderServicePrice(id: 's3', titleAr: 'غسيل متنقل ودليفري', subtitleAr: 'كيماوي وبخار أمام المنزل', price: 150, enabled: false),
            ProviderServicePrice(id: 's4', titleAr: 'شحن وتبديل بطاريات', subtitleAr: 'جامب سريع، فحص دينامو وضمان', price: 90),
            ProviderServicePrice(
              id: 's5',
              titleAr: 'توصيل بنزين طوارئ (92 / 95)',
              subtitleAr: 'جالون أمان 10 أو 20 لتر + توصيل فوري 24/7',
              price: 120,
              enabled: true,
            ),
          ],
          jobs: [
            ProviderJobItem(id: '#TQ-8835', titleAr: 'إصلاح إطار أمامي بالنيتروجين', customerName: 'طارق فؤاد', districtAr: 'الحي الثاني', amount: 120, statusAr: 'جاري التنفيذ', completed: false),
            ProviderJobItem(id: '#TQ-8829', titleAr: 'شحن بطارية وفحص دينامو', customerName: 'منى عادل', districtAr: 'كمبوند حسن علام', amount: 100, statusAr: 'مكتمل', completed: true),
            ProviderJobItem(id: '#TQ-8814', titleAr: 'تغيير استبن سريع', customerName: 'يوسف نبيل', districtAr: 'طريق السويس', amount: 110, statusAr: 'مكتمل', completed: true),
          ],
          reviews: [
            ProviderReviewItem(customerName: 'أحمد عبد الرحمن', stars: 5, commentAr: 'سرعة استجابة رائعة وأسلوب محترم جداً.', dateAr: 'اليوم'),
            ProviderReviewItem(customerName: 'هدى محمود', stars: 5, commentAr: 'التزام تام بالسعر المعلن ومعدات نظيفة.', dateAr: 'أمس'),
            ProviderReviewItem(customerName: 'محمود شريف', stars: 4, commentAr: 'وصل خلال 10 دقائق على طريق السويس.', dateAr: 'منذ 3 أيام'),
          ],
        ));

  void toggleOnline(bool v) => emit(state.copyWith(isOnline: v));
  void setRadius(double km) => emit(state.copyWith(coverageRadiusKm: km));
  void setRequestFilter(String filter) => emit(state.copyWith(requestFilter: filter));

  void setFuelCapabilities({bool? octane92, bool? octane95, int? maxLiters}) => emit(state.copyWith(
        supportsOctane92: octane92 ?? state.supportsOctane92,
        supportsOctane95: octane95 ?? state.supportsOctane95,
        maxFuelLiters: maxLiters ?? state.maxFuelLiters,
      ));

  void updateRegistration({String? name, String? phone, String? address}) => emit(state.copyWith(
        businessName: name ?? state.businessName,
        phone: phone ?? state.phone,
        address: address ?? state.address,
      ));

  void toggleUploadLogo() => emit(state.copyWith(uploadedLogo: !state.uploadedLogo));
  void toggleUploadDoc() => emit(state.copyWith(uploadedCommercialReg: !state.uploadedCommercialReg));
  void approveAccountForDemo() => emit(state.copyWith(isApproved: true));

  void toggleService(String id, bool enabled) {
    final list = state.services.map((s) => s.id == id ? s.copyWith(enabled: enabled) : s).toList();
    emit(state.copyWith(services: list));
  }

  void updateServicePrice(String id, int price) {
    final list = state.services.map((s) => s.id == id ? s.copyWith(price: price) : s).toList();
    emit(state.copyWith(services: list));
  }

  void dismissRequest(String id) {
    final list = state.requests.where((r) => r.id != id).toList();
    emit(state.copyWith(requests: list));
  }

  void submitOffer(String requestId, int price, {bool acceptCounter = false}) {
    final idx = state.requests.indexWhere((r) => r.id == requestId);
    if (idx < 0) return;
    final req = state.requests[idx];
    final updated = req.copyWith(offerSubmittedPrice: price, accepted: acceptCounter);
    final list = List<IncomingRequest>.from(state.requests)..[idx] = updated;
    final newJobs = acceptCounter
        ? [
            ProviderJobItem(
              id: req.id,
              titleAr: req.titleAr,
              customerName: req.customerName,
              districtAr: req.locationAr,
              amount: price,
              statusAr: 'تم القبول • في الطريق',
              completed: false,
            ),
            ...state.jobs,
          ]
        : state.jobs;
    emit(state.copyWith(
      requests: list,
      jobs: newJobs,
      completedToday: acceptCounter ? state.completedToday + 1 : state.completedToday,
      netEarningsToday: acceptCounter ? state.netEarningsToday + price : state.netEarningsToday,
    ));
  }
}
