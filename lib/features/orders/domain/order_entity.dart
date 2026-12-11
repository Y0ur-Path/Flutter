import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/widgets/payment_badge.dart';
import '../../services/domain/service_models.dart';

enum OrderStatus {
  searching,
  accepted,
  enRoute,
  inProgress,
  awaitingPayment,
  completed,
  cancelled,
}

class OrderMilestone extends Equatable {
  const OrderMilestone({required this.titleAr, required this.subtitleAr, required this.timeLabel});
  final String titleAr;
  final String subtitleAr;
  final String timeLabel;

  @override
  List<Object?> get props => [titleAr, subtitleAr, timeLabel];
}

class OrderEntity extends Equatable {
  const OrderEntity({
    required this.id,
    required this.invoiceId,
    required this.category,
    required this.serviceTitleAr,
    required this.status,
    required this.providerName,
    required this.providerRoleAr,
    required this.providerRating,
    required this.providerReviewCount,
    required this.providerPhone,
    required this.vehicleName,
    required this.vehiclePlateLetters,
    required this.vehiclePlateNumbers,
    required this.techVehicleLabel,
    required this.techPlateLetters,
    required this.techPlateNumbers,
    required this.addressAr,
    required this.landmarkAr,
    required this.customerPos,
    required this.techPos,
    required this.etaMinutes,
    required this.distanceKm,
    required this.basePrice,
    required this.discountAmount,
    required this.finalPrice,
    required this.paymentMethod,
    required this.dateLabel,
    required this.timeLabel,
    this.promoCode,
    this.paymentReference,
    this.rating,
    this.reviewTags = const [],
    this.reviewNote,
    this.tipAmount = 0,
    this.milestones = const [],
  });

  final String id;
  final String invoiceId;
  final ServiceCategoryId category;
  final String serviceTitleAr;
  final OrderStatus status;
  final String providerName;
  final String providerRoleAr;
  final double providerRating;
  final int providerReviewCount;
  final String providerPhone;
  final String vehicleName;
  final String vehiclePlateLetters;
  final String vehiclePlateNumbers;
  final String techVehicleLabel;
  final String techPlateLetters;
  final String techPlateNumbers;
  final String addressAr;
  final String landmarkAr;
  final LatLng customerPos;
  final LatLng techPos;
  final int etaMinutes;
  final double distanceKm;
  final int basePrice;
  final int discountAmount;
  final int finalPrice;
  final PayMethod paymentMethod;
  final String dateLabel;
  final String timeLabel;
  final String? promoCode;
  final String? paymentReference;
  final int? rating;
  final List<String> reviewTags;
  final String? reviewNote;
  final int tipAmount;
  final List<OrderMilestone> milestones;

  bool get isActive =>
      status == OrderStatus.searching ||
      status == OrderStatus.accepted ||
      status == OrderStatus.enRoute ||
      status == OrderStatus.inProgress ||
      status == OrderStatus.awaitingPayment;

  OrderEntity copyWith({
    OrderStatus? status,
    LatLng? techPos,
    int? etaMinutes,
    double? distanceKm,
    PayMethod? paymentMethod,
    String? paymentReference,
    int? rating,
    List<String>? reviewTags,
    String? reviewNote,
    int? tipAmount,
    List<OrderMilestone>? milestones,
  }) =>
      OrderEntity(
        id: id,
        invoiceId: invoiceId,
        category: category,
        serviceTitleAr: serviceTitleAr,
        status: status ?? this.status,
        providerName: providerName,
        providerRoleAr: providerRoleAr,
        providerRating: providerRating,
        providerReviewCount: providerReviewCount,
        providerPhone: providerPhone,
        vehicleName: vehicleName,
        vehiclePlateLetters: vehiclePlateLetters,
        vehiclePlateNumbers: vehiclePlateNumbers,
        techVehicleLabel: techVehicleLabel,
        techPlateLetters: techPlateLetters,
        techPlateNumbers: techPlateNumbers,
        addressAr: addressAr,
        landmarkAr: landmarkAr,
        customerPos: customerPos,
        techPos: techPos ?? this.techPos,
        etaMinutes: etaMinutes ?? this.etaMinutes,
        distanceKm: distanceKm ?? this.distanceKm,
        basePrice: basePrice,
        discountAmount: discountAmount,
        finalPrice: finalPrice,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        dateLabel: dateLabel,
        timeLabel: timeLabel,
        promoCode: promoCode,
        paymentReference: paymentReference ?? this.paymentReference,
        rating: rating ?? this.rating,
        reviewTags: reviewTags ?? this.reviewTags,
        reviewNote: reviewNote ?? this.reviewNote,
        tipAmount: tipAmount ?? this.tipAmount,
        milestones: milestones ?? this.milestones,
      );

  @override
  List<Object?> get props => [id, status, techPos, etaMinutes, paymentMethod, paymentReference, rating, tipAmount];
}
