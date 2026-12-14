import '../../../../../core/domain/result.dart';
import '../entities/seller_dashboard_summary.dart';

/// Domain repository contract strictly scoped to Seller/Admin dashboard operations.
abstract class SellerDashboardRepository {
  Future<Result<SellerDashboardSummary>> getSellerDashboardSummary({
    int recentLimit = 3,
  });
}
