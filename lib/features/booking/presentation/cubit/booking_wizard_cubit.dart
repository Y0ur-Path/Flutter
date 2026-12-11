import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/sherouk.dart';
import '../../../../core/widgets/payment_badge.dart';
import '../../../services/domain/service_models.dart';
import '../../../vehicles/domain/vehicle_entity.dart';

enum ServiceDeliveryMode { mobile, center }

class BookingDraft extends Equatable {
  const BookingDraft({
    this.categoryId = ServiceCategoryId.tires,
    this.deliveryMode = ServiceDeliveryMode.mobile,
    this.vehicle,
    this.location = const LatLng(30.1285, 31.6120),
    this.districtAr = 'الحي الثاني - مدينة الشروق',
    this.landmarkNote = 'مجاورة 3، أمام كمبوند حسن علام بوابة 2',
    this.isImmediate = true,
    this.scheduledDay = 'اليوم',
    this.scheduledSlot = '02:00 م - 04:00 م',
    this.description = '',
    this.symptoms = const ['مسمار بالإطار'],
    this.photos = const ['صورة 1'],
    this.promoCode = '',
    this.discountPercent = 0,
    this.promoError = false,
    this.preferredPayment = PayMethod.cash,
  });

  final ServiceCategoryId categoryId;
  final ServiceDeliveryMode deliveryMode;
  final VehicleEntity? vehicle;
  final LatLng location;
  final String districtAr;
  final String landmarkNote;
  final bool isImmediate;
  final String scheduledDay;
  final String scheduledSlot;
  final String description;
  final List<String> symptoms;
  final List<String> photos;
  final String promoCode;
  final int discountPercent;
  final bool promoError;
  final PayMethod preferredPayment;

  BookingDraft copyWith({
    ServiceCategoryId? categoryId,
    ServiceDeliveryMode? deliveryMode,
    VehicleEntity? vehicle,
    LatLng? location,
    String? districtAr,
    String? landmarkNote,
    bool? isImmediate,
    String? scheduledDay,
    String? scheduledSlot,
    String? description,
    List<String>? symptoms,
    List<String>? photos,
    String? promoCode,
    int? discountPercent,
    bool? promoError,
    PayMethod? preferredPayment,
  }) =>
      BookingDraft(
        categoryId: categoryId ?? this.categoryId,
        deliveryMode: deliveryMode ?? this.deliveryMode,
        vehicle: vehicle ?? this.vehicle,
        location: location ?? this.location,
        districtAr: districtAr ?? this.districtAr,
        landmarkNote: landmarkNote ?? this.landmarkNote,
        isImmediate: isImmediate ?? this.isImmediate,
        scheduledDay: scheduledDay ?? this.scheduledDay,
        scheduledSlot: scheduledSlot ?? this.scheduledSlot,
        description: description ?? this.description,
        symptoms: symptoms ?? this.symptoms,
        photos: photos ?? this.photos,
        promoCode: promoCode ?? this.promoCode,
        discountPercent: discountPercent ?? this.discountPercent,
        promoError: promoError ?? this.promoError,
        preferredPayment: preferredPayment ?? this.preferredPayment,
      );

  @override
  List<Object?> get props => [
        categoryId,
        deliveryMode,
        vehicle,
        location,
        districtAr,
        landmarkNote,
        isImmediate,
        scheduledDay,
        scheduledSlot,
        description,
        symptoms,
        photos,
        promoCode,
        discountPercent,
        promoError,
        preferredPayment,
      ];
}

class BookingWizardCubit extends Cubit<BookingDraft> {
  BookingWizardCubit() : super(const BookingDraft());

  void startBooking(ServiceCategoryId cat, {ServiceDeliveryMode mode = ServiceDeliveryMode.mobile, VehicleEntity? vehicle}) {
    emit(BookingDraft(categoryId: cat, deliveryMode: mode, vehicle: vehicle));
  }

  void setCategory(ServiceCategoryId cat) => emit(state.copyWith(categoryId: cat));
  void setDeliveryMode(ServiceDeliveryMode mode) => emit(state.copyWith(deliveryMode: mode));
  void setVehicle(VehicleEntity vehicle) => emit(state.copyWith(vehicle: vehicle));

  void setLocation(LatLng pos, {String? districtAr}) =>
      emit(state.copyWith(location: pos, districtAr: districtAr ?? state.districtAr));

  void setLandmarkNote(String note) => emit(state.copyWith(landmarkNote: note));
  void setImmediate(bool immediate) => emit(state.copyWith(isImmediate: immediate));
  void setSchedule({String? day, String? slot}) =>
      emit(state.copyWith(scheduledDay: day ?? state.scheduledDay, scheduledSlot: slot ?? state.scheduledSlot));
  void setDescription(String text) => emit(state.copyWith(description: text));

  void toggleSymptom(String s) {
    final list = List<String>.from(state.symptoms);
    list.contains(s) ? list.remove(s) : list.add(s);
    emit(state.copyWith(symptoms: list));
  }

  void addMockPhoto() {
    if (state.photos.length >= 3) return;
    emit(state.copyWith(photos: [...state.photos, 'صورة ${state.photos.length + 1}']));
  }

  void removePhoto(int idx) {
    final list = List<String>.from(state.photos)..removeAt(idx);
    emit(state.copyWith(photos: list));
  }

  bool applyPromo(String raw) {
    final code = raw.trim().toUpperCase();
    final discount = Sherouk.promoCodes[code];
    if (discount != null) {
      emit(state.copyWith(promoCode: code, discountPercent: discount, promoError: false));
      return true;
    }
    emit(state.copyWith(promoCode: code, discountPercent: 0, promoError: code.isNotEmpty));
    return false;
  }

  void clearPromo() => emit(state.copyWith(promoCode: '', discountPercent: 0, promoError: false));
  void setPaymentMethod(PayMethod method) => emit(state.copyWith(preferredPayment: method));
}
