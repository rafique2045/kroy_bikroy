import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radii.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/utils/formatters.dart';
import '../../domain/entities/seller_product.dart';

/// Displays real store inventory valuation, stock health breakdown, and API income status.
class SellerStoreInsightsCard extends StatelessWidget {
  const SellerStoreInsightsCard({
    super.key,
    required this.stats,
    required this.onFilterTap,
  });

  final SellerInventoryStats stats;
  final ValueChanged<SellerInventoryFilter> onFilterTap;

  @override
  Widget build(BuildContext context) {
    final healthyStock = (stats.inStockCount - stats.lowStockCount).clamp(0, stats.inStockCount);
    final totalBarSegments = healthyStock + stats.lowStockCount + stats.outOfStockCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Catalog Valuation & Income Insights Summary Card
        Container(
          padding: const EdgeInsets.all(AppSpacing.s20),
          decoration: BoxDecoration(
            color: AppColors.oat,
            borderRadius: AppRadii.radius20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Inventory valuation',
                          style: AppTypography.small(color: AppColors.cocoa),
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        Text(
                          Formatters.usd(stats.catalogValue),
                          style: AppTypography.title(color: AppColors.forest),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.paper,
                      borderRadius: AppRadii.radiusPill,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      '${stats.totalUnits} units',
                      style: AppTypography.label(color: AppColors.forest),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Average SKU price',
                    style: AppTypography.small(color: AppColors.cocoa),
                  ),
                  Text(
                    Formatters.usd(stats.averagePrice),
                    style: AppTypography.bodyStrong(color: AppColors.ink),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Sales & net income',
                    style: AppTypography.small(color: AppColors.cocoa),
                  ),
                  Text(
                    'Pending backend API',
                    style: AppTypography.label(color: AppColors.cocoa),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s4),
              Text(
                'Order revenue and payout tracking require a seller-orders endpoint (current API only exposes buyer-owned /orders).',
                style: AppTypography.small(color: AppColors.cocoa),
              ),
              if (totalBarSegments > 0) ...[
                const SizedBox(height: AppSpacing.s16),
                Text(
                  'Stock distribution',
                  style: AppTypography.small(color: AppColors.cocoa),
                ),
                const SizedBox(height: AppSpacing.s8),
                ClipRRect(
                  borderRadius: AppRadii.radiusPill,
                  child: SizedBox(
                    height: 10,
                    child: Row(
                      children: [
                        if (healthyStock > 0)
                          Expanded(
                            flex: healthyStock,
                            child: Container(color: AppColors.forest),
                          ),
                        if (stats.lowStockCount > 0)
                          Expanded(
                            flex: stats.lowStockCount,
                            child: Container(color: AppColors.sand),
                          ),
                        if (stats.outOfStockCount > 0)
                          Expanded(
                            flex: stats.outOfStockCount,
                            child: Container(color: AppColors.terra),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s8),
                Wrap(
                  spacing: AppSpacing.s12,
                  runSpacing: AppSpacing.s4,
                  children: [
                    _LegendDot(color: AppColors.forest, label: 'Healthy: $healthyStock'),
                    _LegendDot(color: AppColors.sand, label: 'Low (1–10): ${stats.lowStockCount}'),
                    _LegendDot(color: AppColors.terra, label: 'Out: ${stats.outOfStockCount}'),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.gridRowGap),
        // Two tappable inventory KPI cards matching Figma `Sell` (`36:585`)
        Row(
          children: [
            Expanded(
              child: _InventoryMetricTile(
                label: 'In stock',
                value: stats.inStockCount,
                sublabel: 'Active in Shop',
                onTap: () => onFilterTap(SellerInventoryFilter.available),
              ),
            ),
            const SizedBox(width: AppSpacing.gridGutter),
            Expanded(
              child: _InventoryMetricTile(
                label: 'Low stock',
                value: stats.lowStockCount,
                sublabel: '1–10 units left',
                highlightWarn: stats.lowStockCount > 0,
                onTap: () => onFilterTap(SellerInventoryFilter.low),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gridRowGap),
        Row(
          children: [
            Expanded(
              child: _InventoryMetricTile(
                label: 'Out of stock',
                value: stats.outOfStockCount,
                sublabel: 'Needs restock',
                highlightDanger: stats.outOfStockCount > 0,
                onTap: () => onFilterTap(SellerInventoryFilter.out),
              ),
            ),
            const SizedBox(width: AppSpacing.gridGutter),
            Expanded(
              child: _InventoryMetricTile(
                label: 'All products',
                value: stats.totalListings,
                sublabel: 'Store catalog',
                onTap: () => onFilterTap(SellerInventoryFilter.all),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _InventoryMetricTile extends StatelessWidget {
  const _InventoryMetricTile({
    required this.label,
    required this.value,
    required this.sublabel,
    required this.onTap,
    this.highlightWarn = false,
    this.highlightDanger = false,
  });

  final String label;
  final int value;
  final String sublabel;
  final VoidCallback onTap;
  final bool highlightWarn;
  final bool highlightDanger;

  @override
  Widget build(BuildContext context) {
    final valueColor = highlightDanger
        ? AppColors.terra
        : (highlightWarn ? AppColors.cocoa : AppColors.forest);

    return Material(
      color: AppColors.oat,
      borderRadius: AppRadii.radius20,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.radius20,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.small(color: AppColors.cocoa),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                value.toString(),
                style: AppTypography.title(color: valueColor),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                sublabel,
                style: AppTypography.small(color: AppColors.cocoa),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.s4),
        Text(
          label,
          style: AppTypography.small(color: AppColors.cocoa),
        ),
      ],
    );
  }
}
