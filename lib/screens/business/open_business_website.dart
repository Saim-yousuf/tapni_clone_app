import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tapni_app/models/business_website/business_website_models.dart';
import 'package:tapni_app/models/link_template.dart';
import 'package:tapni_app/providers/profile_provider.dart';
import 'package:tapni_app/repository/business_website_repo.dart';
import 'package:tapni_app/screens/business_website/booking_schedule_screen.dart';
import 'package:tapni_app/screens/business_website/business_website_hours_screen.dart';
import 'package:tapni_app/screens/business_website/business_website_ordering_screen.dart';
import 'package:tapni_app/screens/business_website/business_website_settings_screen.dart';
import 'package:tapni_app/screens/business_website/business_website_setup_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/business_features.dart';
import 'package:tapni_app/widgets/app_toast.dart';

enum BusinessSitePage { catalog, settings, hours, ordering, schedule }

Future<void> openBusinessWebsite(
  BuildContext context, {
  BusinessSitePage page = BusinessSitePage.catalog,
  String? websiteType,
  LinkTemplate? template,
}) async {
  final profile = context.read<ProfileProvider>().profile;
  final businessType = resolveBusinessTypeForRouting(
    businessType: profile.businessType,
    businessCategory: profile.businessCategory,
  );
  final type = websiteType ?? websiteTypeForBusinessType(businessType);
  final repo = BusinessWebsiteRepo();
  final res = await repo.getMine(websiteType: type);
  if (!context.mounted) return;

  final BusinessWebsite? website =
      res.success ? repo.parseWebsite(res.data) : null;
  if (website == null && !res.success && res.statusCode != 404) {
    showAppToast(
      context,
      res.message ?? 'Could not open your website',
      kind: AppToastKind.error,
    );
    return;
  }

  final Widget screen;
  if (website == null) {
    screen = BusinessWebsiteSetupScreen(
      linkTemplate: template,
      websiteType: type,
      businessType: businessType.isEmpty ? null : businessType,
    );
  } else {
    screen = switch (page) {
      BusinessSitePage.hours => BusinessWebsiteHoursScreen(website: website),
      BusinessSitePage.ordering =>
        BusinessWebsiteOrderingScreen(website: website),
      BusinessSitePage.schedule => BookingScheduleScreen(website: website),
      _ => BusinessWebsiteSettingsScreen(
          initialWebsite: website,
          linkTemplate: template,
          initialTab: page == BusinessSitePage.settings ? 1 : 0,
        ),
    };
  }

  await Navigator.of(context).push(AppPageRoute(builder: (_) => screen));
}
