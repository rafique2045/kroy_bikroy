import 'package:equatable/equatable.dart';

import '../../../../auth/domain/entities/user_entity.dart';

/// Aggregated Seller/Admin dashboard metrics and recent user accounts composed from `/users`.
class SellerDashboardSummary extends Equatable {
  const SellerDashboardSummary({
    required this.totalUsers,
    required this.totalAdmins,
    required this.recentUsers,
  });

  final int totalUsers;
  final int totalAdmins;
  final List<UserEntity> recentUsers;

  @override
  List<Object?> get props => [totalUsers, totalAdmins, recentUsers];
}
