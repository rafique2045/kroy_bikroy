import '../../../../../core/domain/result.dart';
import '../entities/seller_dashboard_summary.dart';
import '../repositories/seller_dashboard_repository.dart';

/// Fetches Seller/Admin KPI totals (`All accounts`, `Admins`) and `Recent users`.
class GetSellerDashboardUseCase {
  const GetSellerDashboardUseCase(this._repository);

  final SellerDashboardRepository _repository;

  Future<Result<SellerDashboardSummary>> call({int recentLimit = 3}) {
    final safeLimit = recentLimit < 1 ? 3 : recentLimit;
    return _repository.getSellerDashboardSummary(recentLimit: safeLimit);
  }
}
