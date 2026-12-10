class ExploreFilters {
  final String sort;
  final double? minPrice;
  final double? maxPrice;
  final double? minRating;
  final bool dealsOnly;
  final bool openNow;
  final bool delivery;
  final String? industry;

  const ExploreFilters({
    this.sort = 'distance',
    this.minPrice,
    this.maxPrice,
    this.minRating,
    this.dealsOnly = false,
    this.openNow = false,
    this.delivery = false,
    this.industry,
  });

  ExploreFilters withoutIndustry() => ExploreFilters(
        sort: sort,
        minPrice: minPrice,
        maxPrice: maxPrice,
        minRating: minRating,
        dealsOnly: dealsOnly,
        openNow: openNow,
        delivery: delivery,
      );

  ExploreFilters withoutPrice() => ExploreFilters(
        sort: sort,
        minRating: minRating,
        dealsOnly: dealsOnly,
        openNow: openNow,
        delivery: delivery,
        industry: industry,
      );

  int get activeCount => [
        sort != 'distance',
        minPrice != null || maxPrice != null,
        minRating != null,
        dealsOnly,
        openNow,
        delivery,
        industry != null,
      ].where((on) => on).length;

  Map<String, String> toQuery({required bool items, required bool openHours, required bool deliverable}) {
    return {
      if (sort != 'distance' && (items || !sort.startsWith('price'))) 'sort': sort,
      if (items && minPrice != null) 'minPrice': '$minPrice',
      if (items && maxPrice != null) 'maxPrice': '$maxPrice',
      if (minRating != null) 'minRating': '$minRating',
      if (dealsOnly) 'deals': '1',
      if (openNow && openHours) 'openNow': '1',
      if (delivery && deliverable) 'delivery': '1',
    };
  }
}
