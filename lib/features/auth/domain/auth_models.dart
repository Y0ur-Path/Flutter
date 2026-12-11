import 'package:equatable/equatable.dart';

enum UserRole { customer, provider }

class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    this.isGuest = false,
    this.completedOrders = 4,
    this.loyaltyPoints = 120,
    this.savedAddresses = const [
      'مدينة الشروق - الحي الثاني، المجاورة 3',
      'حي الياقوت - طريق السويس',
      'كمبوند حسن علام - بوابة 2',
    ],
  });

  final String id;
  final String name;
  final String phone;
  final UserRole role;
  final bool isGuest;
  final int completedOrders;
  final int loyaltyPoints;
  final List<String> savedAddresses;

  UserProfile copyWith({
    String? id,
    String? name,
    String? phone,
    UserRole? role,
    bool? isGuest,
    int? completedOrders,
    int? loyaltyPoints,
    List<String>? savedAddresses,
  }) =>
      UserProfile(
        id: id ?? this.id,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        role: role ?? this.role,
        isGuest: isGuest ?? this.isGuest,
        completedOrders: completedOrders ?? this.completedOrders,
        loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
        savedAddresses: savedAddresses ?? this.savedAddresses,
      );

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        id: j['id'] as String,
        name: j['name'] as String,
        phone: j['phone'] as String? ?? '',
        role: (j['role'] as String?) == 'provider' ? UserRole.provider : UserRole.customer,
        isGuest: j['is_guest'] as bool? ?? false,
        completedOrders: j['completed_orders'] as int? ?? 0,
        loyaltyPoints: j['loyalty_points'] as int? ?? 0,
        savedAddresses: (j['saved_addresses'] as List<dynamic>?)?.cast<String>() ?? const [],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'role': role.name,
        'is_guest': isGuest,
        'completed_orders': completedOrders,
        'loyalty_points': loyaltyPoints,
        'saved_addresses': savedAddresses,
      };

  @override
  List<Object?> get props => [id, name, phone, role, isGuest, completedOrders, loyaltyPoints, savedAddresses];
}
