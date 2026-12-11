import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

enum ServiceCategoryId {
  carWash,
  tires,
  mobileMaint,
  fuel,
  winch,
  battery,
  centerBooking,
  comprehensiveSos,
}

class ServiceCategory extends Equatable {
  const ServiceCategory({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.subtitleAr,
    required this.subtitleEn,
    required this.badgeAr,
    required this.badgeEn,
    required this.etaMinutes,
    required this.minPrice,
    required this.maxPrice,
    required this.icon,
    required this.accentColor,
    required this.subServicesAr,
  });

  final ServiceCategoryId id;
  final String titleAr;
  final String titleEn;
  final String subtitleAr;
  final String subtitleEn;
  final String badgeAr;
  final String badgeEn;
  final int etaMinutes;
  final int minPrice;
  final int maxPrice;
  final IconData icon;
  final Color accentColor;
  final List<String> subServicesAr;

  @override
  List<Object?> get props => [id, titleAr, minPrice, maxPrice];
}

class ServiceProviderItem extends Equatable {
  const ServiceProviderItem({
    required this.id,
    required this.name,
    required this.roleAr,
    required this.districtAr,
    required this.distanceKm,
    required this.etaMinutes,
    required this.rating,
    required this.reviewCount,
    required this.startingPrice,
    required this.isMobile,
    required this.tags,
    required this.categories,
    this.phone = '+201023456789',
  });

  final String id;
  final String name;
  final String roleAr;
  final String districtAr;
  final double distanceKm;
  final int etaMinutes;
  final double rating;
  final int reviewCount;
  final int startingPrice;
  final bool isMobile;
  final List<String> tags;
  final List<ServiceCategoryId> categories;
  final String phone;

  @override
  List<Object?> get props => [id, name, distanceKm, startingPrice];
}

enum DirectoryCategory {
  all,
  police,
  hospital,
  fuel,
  cafe,
  workshops,
  carWash,
  winches,
}

class DirectoryPlace extends Equatable {
  const DirectoryPlace({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.addressAr,
    required this.category,
    required this.distanceKm,
    required this.position,
    required this.phone,
    required this.badgesAr,
    this.isOpen24 = true,
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final String addressAr;
  final DirectoryCategory category;
  final double distanceKm;
  final LatLng position;
  final String phone;
  final List<String> badgesAr;
  final bool isOpen24;

  @override
  List<Object?> get props => [id, nameAr, category, distanceKm];
}
