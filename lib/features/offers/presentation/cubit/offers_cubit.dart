import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/payment_badge.dart';
import '../../domain/offer_entity.dart';

abstract class OffersRepository {
  List<OfferEntity> getOffersForOrder(String orderId, {int discountPercent = 0});
}

class MockOffersRepository implements OffersRepository {
  @override
  List<OfferEntity> getOffersForOrder(String orderId, {int discountPercent = 0}) {
    int applyDisc(int base) => discountPercent > 0 ? (base * (100 - discountPercent) / 100).round() : base;
    return [
      OfferEntity(
        id: 'off-1',
        orderId: orderId,
        providerName: 'مركز كويك تاير الشروق',
        roleTitle: 'فني إطارات وصيانة متنقلة معتمد',
        rating: 4.9,
        reviewCount: 214,
        distanceKm: 1.4,
        etaMinutes: 12,
        originalPrice: 120,
        discountedPrice: applyDisc(120),
        warrantyDays: 7,
        paymentMethods: const [PayMethod.cash, PayMethod.vodafoneCash],
        acceptanceRate: 85,
        vehicleLabel: 'فان متنقل • نيسان صني أبيض',
        plateLetters: 'ط ر ق',
        plateNumbers: '789',
        isRecommended: true,
      ),
      OfferEntity(
        id: 'off-2',
        orderId: orderId,
        providerName: 'الأسطى سامح - بنشر سريع',
        roleTitle: 'دورية إنقاذ سريعة بالشروق',
        rating: 4.8,
        reviewCount: 89,
        distanceKm: 0.8,
        etaMinutes: 8,
        originalPrice: 110,
        discountedPrice: applyDisc(110),
        warrantyDays: 5,
        paymentMethods: const [PayMethod.cash],
        acceptanceRate: 78,
        vehicleLabel: 'سيارة خدمة سريعة • سوزوكي',
        plateLetters: 'ش ر و',
        plateNumbers: '441',
      ),
      OfferEntity(
        id: 'off-3',
        orderId: orderId,
        providerName: 'كابتن محمود السعيد',
        roleTitle: 'فني معتمد • طريق السويس والشروق',
        rating: 4.9,
        reviewCount: 184,
        distanceKm: 2.1,
        etaMinutes: 15,
        originalPrice: 125,
        discountedPrice: applyDisc(125),
        warrantyDays: 14,
        paymentMethods: const [PayMethod.cash, PayMethod.vodafoneCash, PayMethod.instaPay],
        acceptanceRate: 90,
        vehicleLabel: 'نيسان صني فان مجهزة',
        plateLetters: 'ش ر و',
        plateNumbers: '552',
      ),
      OfferEntity(
        id: 'off-4',
        orderId: orderId,
        providerName: 'ورشة النور المتنقلة',
        roleTitle: 'صيانة وإطارات متنقلة',
        rating: 4.7,
        reviewCount: 140,
        distanceKm: 2.8,
        etaMinutes: 18,
        originalPrice: 140,
        discountedPrice: applyDisc(140),
        warrantyDays: 7,
        paymentMethods: const [PayMethod.cash, PayMethod.vodafoneCash],
        acceptanceRate: 72,
        vehicleLabel: 'ورشة متنقلة • شيفروليه',
        plateLetters: 'س ع د',
        plateNumbers: '910',
      ),
    ];
  }
}

class OffersState extends Equatable {
  const OffersState({
    this.orderId = '',
    this.offers = const [],
    this.visibleCount = 0,
    this.sort = OfferSort.recommended,
    this.radarComplete = false,
  });

  final String orderId;
  final List<OfferEntity> offers;
  final int visibleCount;
  final OfferSort sort;
  final bool radarComplete;

  List<OfferEntity> get visibleOffers => offers.take(visibleCount).toList();

  List<OfferEntity> get sortedOffers {
    final list = List<OfferEntity>.from(offers);
    switch (sort) {
      case OfferSort.recommended:
        list.sort((a, b) => (b.isRecommended ? 1 : 0).compareTo(a.isRecommended ? 1 : 0));
      case OfferSort.cheapest:
        list.sort((a, b) => a.discountedPrice.compareTo(b.discountedPrice));
      case OfferSort.fastest:
        list.sort((a, b) => a.etaMinutes.compareTo(b.etaMinutes));
      case OfferSort.highestRated:
        list.sort((a, b) => b.rating.compareTo(a.rating));
      case OfferSort.nearest:
        list.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    }
    return list;
  }

  OfferEntity? byId(String id) {
    for (final o in offers) {
      if (o.id == id) return o;
    }
    return null;
  }

  OffersState copyWith({
    String? orderId,
    List<OfferEntity>? offers,
    int? visibleCount,
    OfferSort? sort,
    bool? radarComplete,
  }) =>
      OffersState(
        orderId: orderId ?? this.orderId,
        offers: offers ?? this.offers,
        visibleCount: visibleCount ?? this.visibleCount,
        sort: sort ?? this.sort,
        radarComplete: radarComplete ?? this.radarComplete,
      );

  @override
  List<Object?> get props => [orderId, offers, visibleCount, sort, radarComplete];
}

class OffersCubit extends Cubit<OffersState> {
  OffersCubit(this._repo) : super(const OffersState());

  final OffersRepository _repo;

  void startRadar(String orderId, {int discountPercent = 0}) {
    final all = _repo.getOffersForOrder(orderId, discountPercent: discountPercent);
    emit(OffersState(orderId: orderId, offers: all, visibleCount: 2, radarComplete: false));
  }

  void revealAll() {
    emit(state.copyWith(visibleCount: state.offers.length, radarComplete: true));
  }

  void setSort(OfferSort sort) => emit(state.copyWith(sort: sort));

  /// Sends a counter-offer (max 2 per provider). Returns true if provider accepts.
  bool submitCounterOffer(String offerId, int proposedPrice) {
    final idx = state.offers.indexWhere((o) => o.id == offerId);
    if (idx < 0) return false;
    final offer = state.offers[idx];
    if (offer.counterOfferCount >= 2) return false;

    final acceptableMin = (offer.originalPrice * 0.72).round();
    final accepted = proposedPrice >= acceptableMin;
    final updated = offer.copyWith(
      counterOfferCount: offer.counterOfferCount + 1,
      latestCounterPrice: proposedPrice,
      counterAccepted: accepted,
      discountedPrice: accepted ? proposedPrice : offer.discountedPrice,
    );
    final list = List<OfferEntity>.from(state.offers)..[idx] = updated;
    emit(state.copyWith(offers: list));
    return accepted;
  }
}
