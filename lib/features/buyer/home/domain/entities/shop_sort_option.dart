/// Supported Shop catalog sort options matching Figma (`37:819`) and Postman `?sort=`.
enum ShopSortOption {
  newest('newest', 'Newest', 'Newest'),
  priceAsc('price_asc', 'Price: low to high', 'Price low–high'),
  priceDesc('price_desc', 'Price: high to low', 'Price high–low');

  const ShopSortOption(this.apiValue, this.label, this.compactLabel);

  final String apiValue;
  final String label;
  final String compactLabel;
}
