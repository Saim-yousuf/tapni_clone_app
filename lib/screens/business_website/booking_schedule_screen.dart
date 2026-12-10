import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tapni_app/models/business_website/business_website_models.dart';
import 'package:tapni_app/models/service_schedule.dart';
import 'package:tapni_app/models/social_link.dart';
import 'package:tapni_app/providers/profile_provider.dart';
import 'package:tapni_app/screens/business_website/business_presence_ui.dart';
import 'package:tapni_app/screens/business_website/business_website_setup_screen.dart'
    show catalogTypeFromWebsiteType;
import 'package:tapni_app/utils/catalog_helper.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/biz_ui.dart';
import 'package:tapni_app/widgets/service_booking_schedule_editor.dart';

bool isCateringWebsite(BusinessWebsite website) =>
    (website.templateName ?? '').toLowerCase().contains('cater');

class BookingScheduleScreen extends StatefulWidget {
  const BookingScheduleScreen({super.key, required this.website});

  final BusinessWebsite website;

  @override
  State<BookingScheduleScreen> createState() => _BookingScheduleScreenState();
}

class _BookingScheduleScreenState extends State<BookingScheduleScreen> {
  late ServiceSchedule _schedule;
  bool _saving = false;

  SocialLink? get _link => resolveCatalogInventoryLink(
        links: context.read<ProfileProvider>().profile.socialLinks,
        catalogType: catalogTypeFromWebsiteType(widget.website.websiteType),
        catalogLinkId: widget.website.catalogLinkId,
      );

  @override
  void initState() {
    super.initState();
    var schedule = _link?.serviceSchedule ?? const ServiceSchedule();
    if (isCateringWebsite(widget.website) && !schedule.hasMealWindows) {
      schedule = schedule.copyWith(
        namedSlots: ServiceSchedule.defaultCateringSlots,
      );
    }
    _schedule = schedule;
  }

  Future<void> _save() async {
    if (_saving) return;
    final provider = context.read<ProfileProvider>();
    final linked = _link;
    final links = List<SocialLink>.from(provider.profile.socialLinks);
    final index = linked == null
        ? -1
        : links.indexWhere((l) => l.id == linked.id);
    if (index < 0) {
      showAppToast(
        context,
        'Add your first service, then set the schedule.',
        kind: AppToastKind.warning,
      );
      return;
    }
    if (_schedule.workingDays.isEmpty) {
      showAppToast(
        context,
        'Select at least one working day',
        kind: AppToastKind.warning,
      );
      return;
    }
    setState(() => _saving = true);
    links[index] = linked!.copyWith(serviceSchedule: _schedule);
    final res = await provider.updateLinks(links: links, context: context);
    if (!mounted) return;
    setState(() => _saving = false);
    if (!res.success) {
      showAppToast(
        context,
        res.message ?? 'Could not save schedule',
        kind: AppToastKind.error,
      );
      return;
    }
    showAppToast(context, 'Schedule saved', kind: AppToastKind.success);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return BwPresenceScaffold(
      title: 'Booking schedule',
      bottom: BwBottomCta(
        label: 'Save schedule',
        loading: _saving,
        onPressed: _save,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(
            'Customers can only book inside these days and times.',
            style: BizUi.sub(14),
          ),
          ServiceBookingScheduleEditor(
            schedule: _schedule,
            cateringPreferred: isCateringWebsite(widget.website),
            onChanged: (next) => setState(() => _schedule = next),
          ),
        ],
      ),
    );
  }
}
