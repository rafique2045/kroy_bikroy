import '../../../../../core/domain/result.dart';
import '../../../../../core/network/exceptions/dio_error_mapper.dart';
import '../../../../../core/network/models/api_response_model.dart';
import '../../../../auth/data/models/user_model.dart';
import '../../../../auth/domain/entities/user_entity.dart';
import '../../domain/entities/seller_dashboard_summary.dart';
import '../../domain/repositories/seller_dashboard_repository.dart';
import '../datasources/seller_dashboard_remote_data_source.dart';

/// Concrete [SellerDashboardRepository] composing account metrics via `GET /users`.
class SellerDashboardRepositoryImpl implements SellerDashboardRepository {
  const SellerDashboardRepositoryImpl(this._remoteDataSource);

  final SellerDashboardRemoteDataSource _remoteDataSource;

  @override
  Future<Result<SellerDashboardSummary>> getSellerDashboardSummary({
    int recentLimit = 3,
  }) async {
    try {
      final results = await Future.wait<ApiPaginatedList<UserModel>>([
        _remoteDataSource.fetchUsers(page: 1, limit: 10),
        _remoteDataSource.fetchUsers(
          page: 1,
          limit: 1,
          role: UserRole.seller.apiValue,
        ),
      ]);

      final allUsersRes = results[0];
      final adminsRes = results[1];
      final recentUsers = allUsersRes.items
          .take(recentLimit)
          .map((item) => item.toEntity())
          .toList();

      return Success(
        SellerDashboardSummary(
          totalUsers: allUsersRes.meta.total,
          totalAdmins: adminsRes.meta.total,
          recentUsers: recentUsers,
        ),
      );
    } catch (error) {
      return Err(DioErrorMapper.map(error));
    }
  }
}
