import 'package:equatable/equatable.dart';

import '../../../core/widgets/payment_badge.dart';

enum OfferSort { recommended, cheapest, fastest, highestRated, nearest }

class OfferEntity extends Equatable {
  const OfferEntity({
    required this.id,
    required this.orderId,
    required this.providerName,
    required this.roleTitle,
    required this.rating,
    required this.reviewCount,
    required this.distanceKm,
    required this.etaMinutes,
    required this.originalPrice,
    required this.discountedPrice,
    required this.warrantyDays,
    required this.paymentMethods,
    required this.acceptanceRate,
    required this.vehicleLabel,
    required this.plateLetters,
    required this.plateNumbers,
    this.isRecommended = false,
    this.counterOfferCount = 0,
    this.latestCounterPrice,
    this.counterAccepted,
  });

  final String id;
  final String orderId;
  final String providerName;
  final String roleTitle;
  final double rating;
  final int reviewCount;
  final double distanceKm;
  final int etaMinutes;
  final int originalPrice;
  final int discountedPrice;
  final int warrantyDays;
  final List<PayMethod> paymentMethods;
  final int acceptanceRate;
  final String vehicleLabel;
  final String plateLetters;
  final String plateNumbers;
  final bool isRecommended;
  final int counterOfferCount;
  final int? latestCounterPrice;
  final bool? counterAccepted;

  OfferEntity copyWith({
    int? discountedPrice,
    int? counterOfferCount,
    int? latestCounterPrice,
    bool? counterAccepted,
  }) =>
      OfferEntity(
        id: id,
        orderId: orderId,
        providerName: providerName,
        roleTitle: roleTitle,
        rating: rating,
        reviewCount: reviewCount,
        distanceKm: distanceKm,
        etaMinutes: etaMinutes,
        originalPrice: originalPrice,
        discountedPrice: discountedPrice ?? this.discountedPrice,
        warrantyDays: warrantyDays,
        paymentMethods: paymentMethods,
        acceptanceRate: acceptanceRate,
        vehicleLabel: vehicleLabel,
        plateLetters: plateLetters,
        plateNumbers: plateNumbers,
        isRecommended: isRecommended,
        counterOfferCount: counterOfferCount ?? this.counterOfferCount,
        latestCounterPrice: latestCounterPrice ?? this.latestCounterPrice,
        counterAccepted: counterAccepted ?? this.counterAccepted,
      );

  @override
  List<Object?> get props => [
        id,
        orderId,
        providerName,
        discountedPrice,
        counterOfferCount,
        latestCounterPrice,
        counterAccepted,
      ];
}
