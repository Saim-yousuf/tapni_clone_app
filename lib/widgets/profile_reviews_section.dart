import 'package:flutter/material.dart';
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
  State<ProfileReviewsSection> createState() => ProfileReviewsSectionState();
}

class ProfileReviewsSectionState extends State<ProfileReviewsSection> {
  final _repo = ReviewRepo();

  List<BusinessReview> _businessReviews = [];
  List<ItemReviewSummary> _itemSummaries = [];
  bool _loading = true;
  String? _error;

  bool get isEmpty =>
      !_loading &&
      _error == null &&
      _businessReviews.isEmpty &&
      _itemSummaries.isEmpty;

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

    setState(() {
      _loading = false;
      _businessReviews = _repo.parseReviews(businessRes.data);
      _itemSummaries = summaries;
    });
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

  Future<void> _report(String id) async {
    await _repo.reportReview(id);
    if (!mounted) return;
    showAppToast(context, 'Review reported', kind: AppToastKind.info);
  }

  @override
  Widget build(BuildContext context) {
    if (!Constants.reviewsEnabled) return const SizedBox.shrink();

    final empty = isEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: empty
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
          else if (empty)
            ProfileEmptyState(
              icon: Icons.star_outline_rounded,
              title: 'No reviews yet',
              subtitle: widget.isOwnProfile
                  ? 'Customer reviews will appear here.'
                  : 'Be the first to share your experience.',
            )
          else ...[
            if (_businessReviews.isNotEmpty) ...[
              _ReviewsSummary(reviews: _businessReviews),
              const SizedBox(height: 14),
              ..._businessReviews.asMap().entries.map(
                (e) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: BarqodyReviewCard(
                    review: e.value,
                    appearIndex: e.key,
                    onDelete: () => _report(e.value.id),
                  ),
                ),
              ),
            ],
            if (_itemSummaries.isNotEmpty)
              ..._itemSummaries.map(
                (summary) => _ItemReviewRow(
                  summary: summary,
                  isOwnProfile: widget.isOwnProfile,
                  onWrite: () => _writeItemReview(summary),
                ),
              ),
          ],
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

class _ItemReviewRow extends StatelessWidget {
  final ItemReviewSummary summary;
  final bool isOwnProfile;
  final VoidCallback onWrite;

  const _ItemReviewRow({
    required this.summary,
    required this.isOwnProfile,
    required this.onWrite,
  });

  @override
  Widget build(BuildContext context) {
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
                  summary.targetLabel.isEmpty ? 'Item' : summary.targetLabel,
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
              onPressed: onWrite,
            ),
        ],
      ),
    );
  }
}
