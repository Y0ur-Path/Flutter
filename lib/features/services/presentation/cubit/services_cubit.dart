import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/sherouk.dart';
import '../../data/services_repository.dart';
import '../../domain/service_models.dart';

class HomeState extends Equatable {
  const HomeState({
    required this.selectedDistrict,
    this.searchQuery = '',
    this.categories = const [],
    this.nearbyProviders = const [],
  });

  final Landmark selectedDistrict;
  final String searchQuery;
  final List<ServiceCategory> categories;
  final List<ServiceProviderItem> nearbyProviders;

  List<ServiceCategory> get filteredCategories {
    final q = searchQuery.trim().toLowerCase();
    if (q.isEmpty) return categories;
    return categories
        .where((c) =>
            c.titleAr.toLowerCase().contains(q) ||
            c.titleEn.toLowerCase().contains(q) ||
            c.subtitleAr.toLowerCase().contains(q))
        .toList();
  }

  HomeState copyWith({
    Landmark? selectedDistrict,
    String? searchQuery,
    List<ServiceCategory>? categories,
    List<ServiceProviderItem>? nearbyProviders,
  }) =>
      HomeState(
        selectedDistrict: selectedDistrict ?? this.selectedDistrict,
        searchQuery: searchQuery ?? this.searchQuery,
        categories: categories ?? this.categories,
        nearbyProviders: nearbyProviders ?? this.nearbyProviders,
      );

  @override
  List<Object?> get props => [selectedDistrict, searchQuery, categories, nearbyProviders];
}

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repo)
      : super(HomeState(
          selectedDistrict: Sherouk.districts.first,
          categories: _repo.getCategories(),
          nearbyProviders: _repo.getProviders(),
        ));

  final ServicesRepository _repo;

  void selectDistrict(Landmark d) => emit(state.copyWith(selectedDistrict: d));
  void updateSearch(String q) => emit(state.copyWith(searchQuery: q));

  ServiceCategory categoryById(ServiceCategoryId id) =>
      state.categories.firstWhere((c) => c.id == id, orElse: () => state.categories.first);

  List<ServiceProviderItem> providersFor(ServiceCategoryId id) => _repo.getProviders(category: id);
}

class DirectoryState extends Equatable {
  const DirectoryState({
    this.places = const [],
    this.selectedCategory = DirectoryCategory.all,
    this.searchQuery = '',
    this.showMap = true,
  });

  final List<DirectoryPlace> places;
  final DirectoryCategory selectedCategory;
  final String searchQuery;
  final bool showMap;

  List<DirectoryPlace> get filtered {
    final q = searchQuery.trim().toLowerCase();
    return places.where((p) {
      final catOk = selectedCategory == DirectoryCategory.all || p.category == selectedCategory;
      final qOk = q.isEmpty ||
          p.nameAr.toLowerCase().contains(q) ||
          p.nameEn.toLowerCase().contains(q) ||
          p.addressAr.toLowerCase().contains(q);
      return catOk && qOk;
    }).toList();
  }

  DirectoryState copyWith({
    List<DirectoryPlace>? places,
    DirectoryCategory? selectedCategory,
    String? searchQuery,
    bool? showMap,
  }) =>
      DirectoryState(
        places: places ?? this.places,
        selectedCategory: selectedCategory ?? this.selectedCategory,
        searchQuery: searchQuery ?? this.searchQuery,
        showMap: showMap ?? this.showMap,
      );

  @override
  List<Object?> get props => [places, selectedCategory, searchQuery, showMap];
}

class DirectoryCubit extends Cubit<DirectoryState> {
  DirectoryCubit(ServicesRepository repo) : super(DirectoryState(places: repo.getDirectoryPlaces()));

  void selectCategory(DirectoryCategory cat) => emit(state.copyWith(selectedCategory: cat));
  void updateSearch(String q) => emit(state.copyWith(searchQuery: q));
  void toggleMap() => emit(state.copyWith(showMap: !state.showMap));
}
