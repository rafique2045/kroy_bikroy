import '../../../../../core/config/api_endpoints.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../../../core/network/models/api_response_model.dart';
import '../../../../auth/data/models/user_model.dart';

/// Remote API contract for Seller/Admin Dashboard (`GET /users`).
abstract class SellerDashboardRemoteDataSource {
  Future<ApiPaginatedList<UserModel>> fetchUsers({
    required int page,
    required int limit,
    String? role,
  });
}

/// Dio-backed implementation of [SellerDashboardRemoteDataSource].
class SellerDashboardRemoteDataSourceImpl
    implements SellerDashboardRemoteDataSource {
  const SellerDashboardRemoteDataSourceImpl(this._client);

  final DioClient _client;

  @override
  Future<ApiPaginatedList<UserModel>> fetchUsers({
    required int page,
    required int limit,
    String? role,
  }) async {
    final query = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (role != null && role.isNotEmpty) 'role': role,
    };

    final response = await _client.get(
      ApiEndpoints.users,
      queryParameters: query,
    );

    return ApiResponseModel.parsePaginatedList(
      response,
      UserModel.fromJson,
      fallbackPage: page,
      fallbackLimit: limit,
    );
  }
}
