import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tapni_app/widgets/profile_photo_avatar.dart';
import 'package:tapni_app/providers/profile_provider.dart';
import 'package:tapni_app/providers/subscription_provider.dart';
import 'package:tapni_app/repository/business_feature_repo.dart';
import 'package:tapni_app/screens/banner_ads/banner_ads_plans_screen.dart';
import 'package:tapni_app/screens/booking/booking_calendar_screen.dart';
import 'package:tapni_app/screens/business/open_business_website.dart';
import 'package:tapni_app/screens/business/staff_management_hub_screen.dart';
import 'package:tapni_app/screens/business_profile_screen.dart';
import 'package:tapni_app/screens/loyalty_program/business/loyalty_hub_screen.dart';
import 'package:tapni_app/screens/draws/business_draws_hub_screen.dart';
import 'package:tapni_app/screens/offers/business_offers_screen.dart';
import 'package:tapni_app/screens/pos/pos_connection_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/business_categories.dart';
import 'package:tapni_app/utils/business_features.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/utils/business_tools.dart';
import 'package:tapni_app/widgets/alert.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
import 'package:tapni_app/widgets/biz_ui.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';
import 'package:tapni_app/widgets/business_completeness_sheet.dart';
import 'package:tapni_app/widgets/pro_upgrade_sheet.dart';

class BusinessHomeTab extends StatefulWidget {
  const BusinessHomeTab({super.key});

  @override
  State<BusinessHomeTab> createState() => _BusinessHomeTabState();
}

class _BusinessHomeTabState extends State<BusinessHomeTab> {
  String _opening = '';

  BusinessFeatureAccess _access(dynamic profile) {
    return BusinessFeatureAccess.fromProfile(
      businessType: profile.businessType as String?,
      businessCategory: profile.businessCategory as String?,
      enabledFeatures: (profile.enabledFeatures as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      featuresInitialized: profile.featuresInitialized as bool? ?? false,
    );
  }

  Future<bool> _ensureEnabled(String? featureKey) async {
    if (featureKey == null) return true;
    final access = _access(context.read<ProfileProvider>().profile);
    if (access.isEnabled(featureKey)) return true;
    final res = await BusinessFeatureRepo().activate(featureKey);
    if (!mounted) return false;
    if (!res.success) {
      final message = res.message?.trim() ?? '';
      if (message.toLowerCase().contains('subscription')) {
        SubcriptionSheet.show(context);
      } else {
        showSnackBar(
          context,
          message.isEmpty ? 'Could not open this tool' : message,
          isError: true,
        );
      }
      return false;
    }
    await context.read<ProfileProvider>().fetchProfile();
    return mounted;
  }

  Future<void> _push(Widget screen) =>
      Navigator.of(context).push(AppPageRoute(builder: (_) => screen));

  Future<void> _open(BizTool tool) async {
    if (_opening.isNotEmpty) return;
    final profile = context.read<ProfileProvider>().profile;
    if (!profile.isPro) {
      SubcriptionSheet.show(context);
      return;
    }
    setState(() => _opening = tool.id);
    try {
      if (!await _ensureEnabled(tool.featureKey) || !mounted) return;
      switch (tool.id) {
        case 'catalog':
          await openBusinessWebsite(context);
        case 'website':
          await openBusinessWebsite(context, page: BusinessSitePage.settings);
        case 'hours':
          await openBusinessWebsite(context, page: BusinessSitePage.hours);
        case 'ordering':
          await openBusinessWebsite(context, page: BusinessSitePage.ordering);
        case 'schedule':
          await openBusinessWebsite(context, page: BusinessSitePage.schedule);
        case 'details':
          await _push(const BusinessProfileScreen());
        case 'calendar':
          final id = profile.id ?? '';
          await _push(
            BookingCalendarScreen(
              businessId: id.isEmpty ? null : id,
              title: 'Calendar',
            ),
          );
        case 'staff':
          await _push(const StaffManagementHubScreen());
        case 'pos':
          await _push(const PosConnectionScreen());
        case 'loyalty':
          if (await ensureBusinessProfileComplete(context) && mounted) {
            await _push(const LoyaltyHubScreen());
          }
        case 'offers':
          if (await ensureBusinessProfileComplete(context) && mounted) {
            await _push(const BusinessOffersScreen());
          }
        case 'draws':
          if (await ensureBusinessProfileComplete(context) && mounted) {
            await _push(const BusinessDrawsHubScreen());
          }
        case 'ads':
          if (await ensureBusinessProfileComplete(context) && mounted) {
            await _push(const BannerAdsPlansScreen());
          }
      }
    } finally {
      if (mounted) setState(() => _opening = '');
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>().profile;
    final access = _access(profile);
    final plan = context.watch<SubscriptionProvider>().planState;
    final renew = plan?.needsRenewal == true;
    final name = (profile.businessName ?? '').trim().isNotEmpty
        ? profile.businessName!.trim()
        : profile.name;
    final category = (profile.businessCategory ?? '').trim();

    return ColoredBox(
      color: BizUi.pageBg,
      child: Column(
        children: [
          ColoredBox(
            color: Colors.white,
            child: BarqodyTitleBar(
              title: 'Business',
              onBack: () => Navigator.of(context).maybePop(),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                _header(
                  name: name,
                  subtitle: [
                    if (category.isNotEmpty)
                      businessCategoryLabel(context, category),
                    businessTypeLabel(access.businessType),
                  ].toSet().join(' · '),
                  photo: profile.profilePhotoUrl,
                ),
                if (!profile.isPro || renew) ...[
                  const SizedBox(height: 12),
                  BizGroup(
                    children: [
                      BizRow(
                        icon: Icons.workspace_premium_outlined,
                        title: renew
                            ? plan!.title
                            : 'Your Business plan is not active',
                        subtitle: renew
                            ? plan!.shortMessage
                            : 'Choose a plan to use these tools and take orders.',
                        onTap: () => SubcriptionSheet.show(context),
                      ),
                    ],
                  ),
                ],
                for (final section
                    in businessToolSections(access.businessType)) ...[
                  BizSectionTitle(section.title),
                  BizGroup(
                    children: [
                      for (final tool in section.tools)
                        if (tool.id == 'draws')
                          Padding(
                            padding: const EdgeInsets.all(10),
                            child: DrawGrowHighlightRow(
                              title: localizedBizTool(tool, context.l10n).$1,
                              subtitle: localizedBizTool(tool, context.l10n).$2,
                              loading: _opening == tool.id,
                              onTap: () => _open(tool),
                            ),
                          )
                        else
                          BizRow(
                            icon: tool.icon,
                            title: localizedBizTool(tool, context.l10n).$1,
                            subtitle: localizedBizTool(tool, context.l10n).$2,
                            trailing: _opening == tool.id
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.black,
                                    ),
                                  )
                                : null,
                            onTap: () => _open(tool),
                          ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _header({
    required String name,
    required String subtitle,
    String? photo,
  }) {
    final initial = name.trim().isEmpty
        ? 'B'
        : name.trim().characters.first.toUpperCase();
    final hasPhoto = BarqodyProfilePhoto.canDraw(photo);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: Colors.white,
            backgroundImage: hasPhoto ? NetworkImage(photo!) : null,
            child: hasPhoto
                ? null
                : Text(initial, style: BizUi.title(20)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BizUi.title(18, color: Colors.white),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BizUi.sub().copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
