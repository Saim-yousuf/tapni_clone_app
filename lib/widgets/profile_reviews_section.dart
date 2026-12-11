import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tapni_app/models/business_review.dart';
import 'package:tapni_app/models/catalog_item.dart';
import 'package:tapni_app/models/profile.dart';
import 'package:tapni_app/repository/review_repo.dart';
import 'package:tapni_app/utils/constant.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
import 'package:tapni_app/widgets/profile_empty_state.dart';
import 'package:tapni_app/widgets/review_ui.dart';
import 'package:tapni_app/widgets/app_toast.dart';

export 'package:tapni_app/widgets/review_ui.dart'
    show WriteReviewResult, showWriteReviewSheet;

class ProfileReviewsSection extends StatefulWidget {
  final UserProfile profile;
  final bool isOwnProfile;
  final List<CatalogItem> catalogItems;

  const ProfileReviewsSection({
    super.key,
    required this.profile,
    required this.isOwnProfile,
    this.catalogItems = const [],
  });

  @override
  State<ProfileReviewsSection> createState() => _ProfileReviewsSectionState();
}

class _ProfileReviewsSectionState extends State<ProfileReviewsSection> {
  final _repo = ReviewRepo();
  int _tabIndex = 0;

  List<BusinessReview> _businessReviews = [];
  List<ItemReviewSummary> _itemSummaries = [];
  bool _loading = true;
  String? _error;

  bool get _showItemTab =>
      _itemSummaries.isNotEmpty ||
      (!widget.isOwnProfile && widget.catalogItems.isNotEmpty);

  @override
  void initState() {
    super.initState();
    if (Constants.reviewsEnabled) _load();
  }

  Future<void> _load() async {
    final businessId = widget.profile.id;
    if (businessId == null || businessId.isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    final businessRes = await _repo.listReviews(
      businessId: businessId,
      targetType: 'business',
    );
    final itemsRes = await _repo.listReviews(
      businessId: businessId,
      targetType: 'catalog_item',
    );

    if (!mounted) return;

    if (!businessRes.success) {
      setState(() {
        _loading = false;
        _error = businessRes.message ?? 'Could not load reviews';
      });
      return;
    }

    final summaries = itemsRes.success
        ? _repo.parseItemSummaries(itemsRes.data)
        : <ItemReviewSummary>[];
    final showItems =
        summaries.isNotEmpty ||
        (!widget.isOwnProfile && widget.catalogItems.isNotEmpty);

    setState(() {
      _loading = false;
      _businessReviews = _repo.parseReviews(businessRes.data);
      _itemSummaries = summaries;
      if (!showItems) _tabIndex = 0;
    });
  }

  Future<void> _writeBusinessReview() async {
    final businessId = widget.profile.id;
    if (businessId == null) return;

    final result = await showWriteReviewSheet(
      context,
      title:
          'Review ${widget.profile.name.trim().isNotEmpty ? widget.profile.name : (widget.profile.businessName ?? '')}',
    );
    if (result == null) return;

    final res = await _repo.upsertReview(
      targetType: 'business',
      targetId: businessId,
      businessId: businessId,
      rating: result.rating,
      text: result.text,
      targetLabel: widget.profile.name.trim().isNotEmpty
          ? widget.profile.name
          : (widget.profile.businessName ?? ''),
    );

    if (!mounted) return;
    showAppToast(
      context,
      res.success ? 'Review saved' : (res.message ?? 'Could not save review'),
      kind: res.success ? AppToastKind.success : AppToastKind.error,
    );
    if (res.success) _load();
  }

  Future<void> _writeItemReview(ItemReviewSummary summary) async {
    final businessId = widget.profile.id;
    if (businessId == null) return;

    final result = await showWriteReviewSheet(
      context,
      title: 'Review ${summary.targetLabel}',
    );
    if (result == null) return;

    final res = await _repo.upsertReview(
      targetType: 'catalog_item',
      targetId: summary.targetId,
      businessId: businessId,
      rating: result.rating,
      text: result.text,
      targetLabel: summary.targetLabel,
    );

    if (!mounted) return;
    showAppToast(
      context,
      res.success ? 'Review saved' : (res.message ?? 'Could not save review'),
      kind: res.success ? AppToastKind.success : AppToastKind.error,
    );
    if (res.success) _load();
  }

  Future<void> _writeNewItemReview() async {
    if (widget.catalogItems.isEmpty) {
      showAppToast(
        context,
        'No catalog items to review yet',
        kind: AppToastKind.warning,
      );
      return;
    }

    final item = await showModalBottomSheet<CatalogItem>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(BarqodyChrome.sheetRadius),
        ),
      ),
      builder: (ctx) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 0),
                child: SheetHeader(
                  title: 'Select item or service',
                  onBack: () => Navigator.pop(ctx),
                ),
              ),
              ...widget.catalogItems.map(
                (item) => ListTile(
                  title: Text(item.name),
                  onTap: () => Navigator.pop(ctx, item),
                ),
              ),
            ],
          ),
        );
      },
    );
    if (item == null) return;

    final businessId = widget.profile.id;
    if (businessId == null) return;
    final itemId = item.name;

    final result = await showWriteReviewSheet(
      context,
      title: 'Review ${item.name}',
    );
    if (result == null) return;

    final res = await _repo.upsertReview(
      targetType: 'catalog_item',
      targetId: itemId,
      businessId: businessId,
      rating: result.rating,
      text: result.text,
      targetLabel: item.name,
    );

    if (!mounted) return;
    showAppToast(
      context,
      res.success ? 'Review saved' : (res.message ?? 'Could not save review'),
      kind: res.success ? AppToastKind.success : AppToastKind.error,
    );
    if (res.success) _load();
  }

  Future<void> _report(String id) async {
    await _repo.reportReview(id);
    if (!mounted) return;
    showAppToast(context, 'Review reported', kind: AppToastKind.info);
  }

  @override
  Widget build(BuildContext context) {
    if (!Constants.reviewsEnabled) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!_loading && _error == null && _businessReviews.isNotEmpty)
            _ReviewsSummary(reviews: _businessReviews),
          if (!widget.isOwnProfile && !_loading && _error == null) ...[
            const SizedBox(height: 14),
            PillButton(
              label: _tabIndex == 0 ? 'Write a review' : 'Review an item',
              onPressed: () {
                HapticFeedback.selectionClick();
                _tabIndex == 0 ? _writeBusinessReview() : _writeNewItemReview();
              },
            ),
          ],
          if (_showItemTab) ...[
            const SizedBox(height: 14),
            _ReviewsSegmentedTabs(
              selected: _tabIndex,
              onChanged: (i) {
                HapticFeedback.selectionClick();
                setState(() => _tabIndex = i);
              },
            ),
          ],
          const SizedBox(height: 14),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else if (_error != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: WaUi.body.copyWith(color: BarqodyChrome.secondaryText),
                ),
              ),
            )
          else if (_tabIndex == 0)
            _BusinessReviewsBody(
              reviews: _businessReviews,
              isOwnProfile: widget.isOwnProfile,
              onReport: _report,
            )
          else
            _ItemReviewsBody(
              summaries: _itemSummaries,
              isOwnProfile: widget.isOwnProfile,
              onWriteSummary: _writeItemReview,
            ),
        ],
      ),
    );
  }
}

class _ReviewsSummary extends StatelessWidget {
  final List<BusinessReview> reviews;

  const _ReviewsSummary({required this.reviews});

  @override
  Widget build(BuildContext context) {
    final count = reviews.length;
    final avg = reviews.fold<double>(0, (sum, r) => sum + r.rating) / count;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ReviewUi.cardBg,
        borderRadius: BorderRadius.circular(ReviewUi.cardRadius),
      ),
      child: Row(
        children: [
          Column(
            children: [
              Text(
                avg.toStringAsFixed(1),
                style: WaUi.toolsTitleOf(
                  size: 36,
                  weight: FontWeight.w800,
                  color: Colors.black,
                ),
              ),
              Text(
                '$count review${count == 1 ? '' : 's'}',
                style: WaUi.label.copyWith(color: BarqodyChrome.secondaryText),
              ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              children: [
                for (var star = 5; star >= 1; star--)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 12,
                          child: Text('$star', style: WaUi.label),
                        ),
                        const Icon(
                          Icons.star_rounded,
                          size: 12,
                          color: ReviewUi.starActive,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              minHeight: 6,
                              value:
                                  reviews
                                      .where((r) => r.rating.round() == star)
                                      .length /
                                  count,
                              backgroundColor: const Color(0xFFE5E5EA),
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewsSegmentedTabs extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onChanged;

  const _ReviewsSegmentedTabs({
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegTab(
              selected: selected == 0,
              label: 'Business',
              onTap: () => onChanged(0),
            ),
          ),
          Expanded(
            child: _SegTab(
              selected: selected == 1,
              label: 'Items / Services',
              onTap: () => onChanged(1),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegTab extends StatelessWidget {
  final bool selected;
  final String label;
  final VoidCallback onTap;

  const _SegTab({
    required this.selected,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(17),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? Colors.black : BarqodyChrome.secondaryText,
          ),
        ),
      ),
    );
  }
}

class _BusinessReviewsBody extends StatelessWidget {
  final List<BusinessReview> reviews;
  final bool isOwnProfile;
  final ValueChanged<String> onReport;

  const _BusinessReviewsBody({
    required this.reviews,
    required this.isOwnProfile,
    required this.onReport,
  });

  @override
  Widget build(BuildContext context) {
    if (reviews.isEmpty) {
      return ProfileEmptyState(
        icon: Icons.star_outline_rounded,
        title: 'No business reviews yet',
        subtitle: isOwnProfile
            ? 'Customer reviews will appear here.'
            : 'Be the first to share your experience.',
      );
    }

    return Column(
      children: [
        ...reviews.asMap().entries.map(
          (e) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: BarqodyReviewCard(
              review: e.value,
              appearIndex: e.key,
              onDelete: () => onReport(e.value.id),
            ),
          ),
        ),
      ],
    );
  }
}

class _ItemReviewsBody extends StatelessWidget {
  final List<ItemReviewSummary> summaries;
  final bool isOwnProfile;
  final ValueChanged<ItemReviewSummary> onWriteSummary;

  const _ItemReviewsBody({
    required this.summaries,
    required this.isOwnProfile,
    required this.onWriteSummary,
  });

  @override
  Widget build(BuildContext context) {
    if (summaries.isEmpty) {
      return ProfileEmptyState(
        icon: Icons.inventory_2_outlined,
        title: 'No item reviews yet',
        subtitle: isOwnProfile
            ? 'Reviews for your items and services will show here.'
            : 'Review an item or service you have used.',
      );
    }

    return Column(
      children: [
        ...summaries.map((summary) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
            decoration: BoxDecoration(
              color: ReviewUi.cardBg,
              borderRadius: BorderRadius.circular(ReviewUi.cardRadius),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        summary.targetLabel.isEmpty
                            ? 'Item'
                            : summary.targetLabel,
                        style: WaUi.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 14,
                            color: ReviewUi.starActive,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${summary.avgRating.toStringAsFixed(1)} · ${summary.reviewCount} reviews',
                            style: WaUi.label.copyWith(
                              color: BarqodyChrome.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (!isOwnProfile)
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    onPressed: () => onWriteSummary(summary),
                  ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
