import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/sherouk.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/payment_badge.dart';
import '../../../booking/presentation/cubit/booking_wizard_cubit.dart';
import '../../../offers/domain/offer_entity.dart';
import '../../../services/domain/service_models.dart';
import '../../domain/order_entity.dart';

abstract class OrdersRepository {
  List<OrderEntity> fetchInitialOrders();
}

class MockOrdersRepository implements OrdersRepository {
  @override
  List<OrderEntity> fetchInitialOrders() => [
        const OrderEntity(
          id: '#TQ-8842',
          invoiceId: '#INV-9921',
          category: ServiceCategoryId.tires,
          serviceTitleAr: 'إصلاح بنشر كاوتش متنقل (طوارئ)',
          status: OrderStatus.completed,
          providerName: 'كابتن محمود السعيد',
          providerRoleAr: 'فني إطارات وصيانة متنقلة معتمد',
          providerRating: 4.9,
          providerReviewCount: 214,
          providerPhone: '+201023456789',
          vehicleName: 'كيا سيراتو 2021',
          vehiclePlateLetters: 'أ ب ج',
          vehiclePlateNumbers: '1234',
          techVehicleLabel: 'فان متنقل • نيسان صني أبيض',
          techPlateLetters: 'ش ر و',
          techPlateNumbers: '552',
          addressAr: 'مدينة الشروق - الحي الثاني، كمبوند حسن علام بوابة 2',
          landmarkAr: 'أمام البوابة الرئيسية',
          customerPos: LatLng(30.1285, 31.6120),
          techPos: LatLng(30.1285, 31.6120),
          etaMinutes: 0,
          distanceKm: 1.4,
          basePrice: 120,
          discountAmount: 20,
          finalPrice: 100,
          paymentMethod: PayMethod.vodafoneCash,
          paymentReference: 'VF99412088',
          dateLabel: 'الخميس، 24 أكتوبر',
          timeLabel: '02:45 م',
          promoCode: 'TARIQAK20',
          rating: 5,
          reviewTags: ['في الموعد تماماً', 'سعر عادل وشفاف'],
          milestones: [
            OrderMilestone(titleAr: 'تم إنشاء الطلب واستقبال العروض', subtitleAr: 'فحص أقرب مزودي الخدمة بمدينة الشروق', timeLabel: '02:45 م'),
            OrderMilestone(titleAr: 'قبول عرض كابتن محمود وبدء التحرك', subtitleAr: 'انطلاق الورشة عبر محور جمال عبد الناصر', timeLabel: '02:50 م'),
            OrderMilestone(titleAr: 'وصول الفني لموقع العميل بالشروق', subtitleAr: 'تم الوصول أمام مدخل كمبوند حسن علام', timeLabel: '03:02 م'),
            OrderMilestone(titleAr: 'اكتمال التصليح واعتماد السداد', subtitleAr: 'معالجة الثقب وضبط ضغط النيتروجين', timeLabel: '03:25 م'),
          ],
        ),
        const OrderEntity(
          id: '#TQ-8120',
          invoiceId: '#INV-9104',
          category: ServiceCategoryId.winch,
          serviceTitleAr: 'ونش إنقاذ هيدروليك',
          status: OrderStatus.completed,
          providerName: 'كابتن عصام سالم',
          providerRoleAr: 'سائق ونش إنقاذ معتمد 24/7',
          providerRating: 4.9,
          providerReviewCount: 185,
          providerPhone: '+201098765432',
          vehicleName: 'كيا سيراتو 2021',
          vehiclePlateLetters: 'أ ب ج',
          vehiclePlateNumbers: '1234',
          techVehicleLabel: 'ونش هيدروليك كامل الطبلية',
          techPlateLetters: 'س و ب',
          techPlateNumbers: '8492',
          addressAr: 'طريق السويس - مدخل الشروق 2',
          landmarkAr: 'أمام كارتة السويس',
          customerPos: LatLng(30.1060, 31.6350),
          techPos: LatLng(30.1060, 31.6350),
          etaMinutes: 0,
          distanceKm: 2.1,
          basePrice: 280,
          discountAmount: 0,
          finalPrice: 280,
          paymentMethod: PayMethod.cash,
          dateLabel: '18 مايو',
          timeLabel: '09:10 م',
          rating: 5,
        ),
        const OrderEntity(
          id: '#TQ-7901',
          invoiceId: '#INV-8810',
          category: ServiceCategoryId.battery,
          serviceTitleAr: 'شحن وتقويم بطارية',
          status: OrderStatus.cancelled,
          providerName: 'ورشة النور المتنقلة',
          providerRoleAr: 'كهرباء وبطاريات متنقلة',
          providerRating: 4.7,
          providerReviewCount: 140,
          providerPhone: '+201122334455',
          vehicleName: 'هيونداي إلنترا 2019',
          vehiclePlateLetters: 'س ص ع',
          vehiclePlateNumbers: '8765',
          techVehicleLabel: 'فان خدمة سريعة',
          techPlateLetters: 'م ن و',
          techPlateNumbers: '221',
          addressAr: 'حي الياقوت - الشروق',
          landmarkAr: 'شارع الشباب',
          customerPos: LatLng(30.1150, 31.6000),
          techPos: LatLng(30.1150, 31.6000),
          etaMinutes: 0,
          distanceKm: 1.9,
          basePrice: 80,
          discountAmount: 0,
          finalPrice: 80,
          paymentMethod: PayMethod.cash,
          dateLabel: '02 مايو',
          timeLabel: '11:30 ص',
        ),
      ];
}

class OrdersState extends Equatable {
  const OrdersState({this.orders = const []});
  final List<OrderEntity> orders;

  List<OrderEntity> get activeOrders => orders.where((o) => o.isActive).toList();
  List<OrderEntity> get completedOrders => orders.where((o) => o.status == OrderStatus.completed).toList();
  List<OrderEntity> get cancelledOrders => orders.where((o) => o.status == OrderStatus.cancelled).toList();

  OrderEntity? get primaryActive => activeOrders.isEmpty ? null : activeOrders.first;

  OrderEntity? byId(String id) {
    for (final o in orders) {
      if (o.id == id) return o;
    }
    return orders.isEmpty ? null : orders.first;
  }

  @override
  List<Object?> get props => [orders];
}

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit(OrdersRepository repo) : super(OrdersState(orders: repo.fetchInitialOrders()));

  int _seq = 8850;

  String nextOrderId() {
    _seq++;
    return '#TQ-$_seq';
  }

  OrderEntity createFromOffer({
    required String orderId,
    required BookingDraft draft,
    required OfferEntity offer,
    required String serviceTitleAr,
  }) {
    final base = offer.originalPrice;
    final finalAmt = offer.discountedPrice;
    final disc = (base - finalAmt).clamp(0, base);
    final order = OrderEntity(
      id: orderId,
      invoiceId: '#INV-${_seq + 1050}',
      category: draft.categoryId,
      serviceTitleAr: serviceTitleAr,
      status: OrderStatus.enRoute,
      providerName: offer.providerName,
      providerRoleAr: offer.roleTitle,
      providerRating: offer.rating,
      providerReviewCount: offer.reviewCount,
      providerPhone: '+201023456789',
      vehicleName: draft.vehicle?.displayName ?? 'كيا سيراتو 2021',
      vehiclePlateLetters: draft.vehicle?.plateLetters ?? 'أ ب ج',
      vehiclePlateNumbers: draft.vehicle?.plateNumbers ?? '1234',
      techVehicleLabel: offer.vehicleLabel,
      techPlateLetters: offer.plateLetters,
      techPlateNumbers: offer.plateNumbers,
      addressAr: draft.districtAr,
      landmarkAr: draft.landmarkNote,
      customerPos: draft.location,
      techPos: LatLng(draft.location.latitude - 0.012, draft.location.longitude + 0.012),
      etaMinutes: offer.etaMinutes,
      distanceKm: offer.distanceKm,
      basePrice: base,
      discountAmount: disc,
      finalPrice: finalAmt,
      paymentMethod: draft.preferredPayment,
      dateLabel: 'اليوم',
      timeLabel: 'الآن',
      promoCode: draft.promoCode.isEmpty ? null : draft.promoCode,
      milestones: const [
        OrderMilestone(titleAr: 'تم قبول العرض وتأكيد الحجز', subtitleAr: 'جاري تجهيز العدة والتحرك لموقعك', timeLabel: 'الآن'),
        OrderMilestone(titleAr: 'الفني في الطريق إليك', subtitleAr: 'التحرك عبر محاور مدينة الشروق', timeLabel: 'الآن'),
      ],
    );
    emit(OrdersState(orders: [order, ...state.orders]));
    return order;
  }

  void advanceStage(String orderId) {
    final idx = state.orders.indexWhere((o) => o.id == orderId);
    if (idx < 0) return;
    final o = state.orders[idx];
    final next = switch (o.status) {
      OrderStatus.searching => OrderStatus.accepted,
      OrderStatus.accepted => OrderStatus.enRoute,
      OrderStatus.enRoute => OrderStatus.inProgress,
      OrderStatus.inProgress => OrderStatus.awaitingPayment,
      _ => o.status,
    };
    final midLat = (o.techPos.latitude + o.customerPos.latitude) / 2;
    final midLng = (o.techPos.longitude + o.customerPos.longitude) / 2;
    final updated = o.copyWith(
      status: next,
      techPos: next == OrderStatus.inProgress || next == OrderStatus.awaitingPayment
          ? o.customerPos
          : LatLng(midLat, midLng),
      etaMinutes: next == OrderStatus.inProgress || next == OrderStatus.awaitingPayment
          ? 0
          : (o.etaMinutes / 2).ceil(),
      milestones: [
        ...o.milestones,
        OrderMilestone(
          titleAr: next == OrderStatus.inProgress ? 'وصول الفني وبدء الصيانة' : 'تم إنهاء العمل وجاهز للدفع',
          subtitleAr: o.addressAr,
          timeLabel: 'الآن',
        ),
      ],
    );
    final list = List<OrderEntity>.from(state.orders)..[idx] = updated;
    emit(OrdersState(orders: list));
  }

  void cancelOrder(String orderId) {
    final idx = state.orders.indexWhere((o) => o.id == orderId);
    if (idx < 0) return;
    final list = List<OrderEntity>.from(state.orders)
      ..[idx] = state.orders[idx].copyWith(status: OrderStatus.cancelled);
    emit(OrdersState(orders: list));
  }

  /// Validates reference when paying digitally and marks order completed.
  bool completePayment(String orderId, {required PayMethod method, String? reference}) {
    if (method.needsReference && !Validators.paymentReference(reference ?? '')) {
      return false;
    }
    final idx = state.orders.indexWhere((o) => o.id == orderId);
    if (idx < 0) return false;
    final o = state.orders[idx];
    final list = List<OrderEntity>.from(state.orders)
      ..[idx] = o.copyWith(
        status: OrderStatus.completed,
        paymentMethod: method,
        paymentReference: method.needsReference ? reference?.trim() : null,
        milestones: [
          ...o.milestones,
          OrderMilestone(
            titleAr: 'تم تأكيد السداد بنجاح',
            subtitleAr: method == PayMethod.cash ? 'سداد نقدي مباشر' : 'تحويل رقمي معتمد',
            timeLabel: 'الآن',
          ),
        ],
      );
    emit(OrdersState(orders: list));
    return true;
  }

  void submitReview(
    String orderId, {
    required int stars,
    required List<String> tags,
    String? note,
    int tipAmount = 0,
  }) {
    final idx = state.orders.indexWhere((o) => o.id == orderId);
    if (idx < 0) return;
    final list = List<OrderEntity>.from(state.orders)
      ..[idx] = state.orders[idx].copyWith(
        rating: stars,
        reviewTags: tags,
        reviewNote: note,
        tipAmount: tipAmount,
      );
    emit(OrdersState(orders: list));
  }

  // Ensures default Sherouk center fallback stays referenced cleanly.
  LatLng get fallbackCenter => Sherouk.center;
}
