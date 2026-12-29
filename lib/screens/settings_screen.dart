import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tapni_app/providers/auth_provider.dart';
import 'package:tapni_app/providers/notification_provider.dart';
import 'package:tapni_app/providers/leads_provider.dart';
import 'package:tapni_app/providers/profile_provider.dart';
import 'package:tapni_app/providers/subscription_provider.dart';
import 'package:tapni_app/repository/attendance_repo.dart';
import 'package:tapni_app/models/attendance.dart';
import 'package:tapni_app/screens/linked_devices/account_switcher_sheet.dart';
import 'package:tapni_app/screens/linked_devices/linked_devices_screen.dart';
import 'package:tapni_app/l10n/app_languages.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/providers/locale_provider.dart';
import 'package:tapni_app/screens/app_language_screen.dart';
import 'package:tapni_app/screens/business/business_suite_shell_screen.dart';
import 'package:tapni_app/screens/business_website/business_website_setup_guide_sheet.dart';
import 'package:tapni_app/screens/help/help_center_screen.dart';
import 'package:tapni_app/screens/invitations/invitations_home_screen.dart';
import 'package:tapni_app/screens/phone_auth_screen.dart';
import 'package:tapni_app/screens/loyalty_program/customer/customer_loyalty_home_screen.dart';
import 'package:tapni_app/screens/main_shell.dart';
import 'package:tapni_app/screens/orders/orders_list_screen.dart';
import 'package:tapni_app/screens/payments/customer_payment_center_screen.dart';
import 'package:tapni_app/screens/qr_code_screen.dart';
import 'package:tapni_app/screens/qr_code_sheet.dart';
import 'package:tapni_app/screens/set_username_screen.dart';
import 'package:tapni_app/screens/social_links_screen.dart';
import 'package:tapni_app/screens/workplace_screen.dart';
import 'package:tapni_app/screens/caller_id_setup_screen.dart';
import 'package:tapni_app/screens/draws/business_draws_hub_screen.dart';
import 'package:tapni_app/screens/draws/draws_menu_screen.dart';
import 'package:tapni_app/services/caller_id_service.dart';
import 'package:tapni_app/utils/release_features.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/feedback_dialog.dart';
import 'package:tapni_app/widgets/logout_confirm_dialog.dart';
import 'package:tapni_app/widgets/notification_icon_button.dart';
import 'package:tapni_app/widgets/pro_upgrade_sheet.dart';
import 'package:tapni_app/widgets/wa_tools_widgets.dart';
import 'package:tapni_app/widgets/app_toast.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _pendingInvitationCount = 0;
  bool _updatingVisibility = false;

  @override
  void initState() {
    super.initState();
    _loadPendingInvitations();
  }

  Future<void> _loadPendingInvitations() async {
    if (!ReleaseFeatures.canUseWorkplace) {
      if (mounted && _pendingInvitationCount != 0) {
        setState(() => _pendingInvitationCount = 0);
      }
      return;
    }
    final res = await AttendanceRepo().getMyInvitations();
    if (!mounted) return;
    if (res.success) {
      final invitations = parseAttendanceList(
        res.data,
        AttendanceEmployee.fromJson,
      );
      setState(() => _pendingInvitationCount = invitations.length);
    }
  }

  void _handleLogout(BuildContext context) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final hasOthers = authProvider.hasMultipleAccounts;

    await LogoutConfirmDialog.show(
      context,
      hasOtherAccounts: hasOthers,
      onLogoutThis: () => _performLogout(context, logoutAll: false),
      onLogoutAll: hasOthers
          ? () => _performLogout(context, logoutAll: true)
          : null,
    );
  }

  Future<void> _performLogout(
    BuildContext context, {
    required bool logoutAll,
  }) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    Provider.of<ProfileProvider>(context, listen: false).clearData();
    Provider.of<LeadsProvider>(context, listen: false).clearData();
    Provider.of<NotificationProvider>(context, listen: false).clearData();
    Provider.of<SubscriptionProvider>(context, listen: false).clearData();

    final switched = await authProvider.logout(logoutAll: logoutAll);
    if (!context.mounted) return;

    if (switched && !logoutAll) {
      final subProvider = Provider.of<SubscriptionProvider>(
        context,
        listen: false,
      );
      await subProvider.checkSubscriptionStatus();
      final profileProvider = Provider.of<ProfileProvider>(
        context,
        listen: false,
      );
      await profileProvider.fetchProfile();
      if (!context.mounted) return;
      // Root navigator clears the logout confirm dialog too.
      Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
        AppPageRoute(builder: (_) => const MainShell()),
        (route) => false,
      );
      return;
    }

    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      AppPageRoute(builder: (_) => const PhoneAuthScreen()),
      (route) => false,
    );
  }

  Future<void> _toggleProfileVisibility(bool isPublic) async {
    if (_updatingVisibility) return;
    setState(() => _updatingVisibility = true);

    final response = await Provider.of<ProfileProvider>(
      context,
      listen: false,
    ).updateProfileVisibility(isPublic: isPublic, context: context);

    if (!mounted) return;
    setState(() => _updatingVisibility = false);

    if (!response.success) {
      final errorMessage = (response.message ?? '').trim();
      showAppToast(
        context,
        errorMessage.isNotEmpty
            ? errorMessage
            : context.l10n.couldNotUpdateProfileVisibility,
        kind: AppToastKind.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = Provider.of<ProfileProvider>(context).profile;
    final notifications = Provider.of<NotificationProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context);
    final languageSubtitle = localeProvider.isSystemLanguage
        ? context.l10n.phoneLanguage
        : (localeProvider.selectedLanguage?.displayName ??
              AppLanguages.findByCode('en')!.displayName);

    final planState = context.watch<SubscriptionProvider>().planState;
    return Scaffold(
      backgroundColor: WaUi.toolsScaffold,
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 50),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WaToolsHeader(
                title: context.l10n.tools,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.photo_camera_outlined, size: 24),
                    color: WaUi.primaryText,
                    onPressed: () {
                      Navigator.of(
                        context,
                      ).push(AppPageRoute(builder: (_) => QrCodeScreen()));
                    },
                  ),
                  NotificationIconButton(),
                ],
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    WaSectionHeader('How to'),
                    WaHowToRow(
                      cards: [
                        WaHowToCard(
                          icon: Icons.campaign_outlined,
                          label: 'Run a giveaway for your followers',
                          dark: true,
                          onTap: () => Navigator.of(context).push(
                            AppPageRoute(
                              builder: (_) => const BusinessDrawsHubScreen(),
                            ),
                          ),
                        ),
                        WaHowToCard(
                          icon: Icons.qr_code_2_rounded,
                          label: 'Share your card with a QR code',
                          onTap: () => SharingProfileSheet.show(context),
                        ),
                        WaHowToCard(
                          icon: Icons.link_rounded,
                          label: 'Add social and website links',
                          onTap: () => Navigator.of(context).push(
                            AppPageRoute(
                              builder: (_) => const SocialLinksScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),

                    WaSectionHeader('Grow your business'),
                    if (ReleaseFeatures.canShowBusinessSuite)
                      profile.isPro || planState?.needsRenewal == true
                          ? WaToolsListTile(
                              icon: Icons.storefront_outlined,
                              title: 'Business Suite',
                              subtitle:
                                  'Orders, bookings, team, loyalty, ads & more',
                              showBadge: notifications.hasUnreadOrders,
                              onTap: () {
                                Navigator.of(context).push(
                                  AppPageRoute(
                                    builder: (_) =>
                                        const BusinessSuiteShellScreen(
                                          initialTab: 0,
                                        ),
                                  ),
                                );
                              },
                            )
                          : WaToolsListTile(
                              icon: Icons.storefront_outlined,
                              title: context.l10n.tryBusinessPro,
                              subtitle:
                                  context.l10n.unlockBusinessProDescription,
                              onTap: () => SubcriptionSheet.show(context),
                            ),
                    if (planState != null && planState.state != 'none')
                      WaToolsListTile(
                        icon: Icons.workspace_premium_outlined,
                        title: 'My plan',
                        subtitle: planState.summary,
                        onTap: () => SubcriptionSheet.show(context),
                      ),
                    if (ReleaseFeatures.canUseShopping ||
                        ReleaseFeatures.canOpenPublicWebsite)
                      WaToolsListTile(
                        icon: Icons.campaign_outlined,
                        title: 'Draws',
                        subtitle: 'Run a draw or see the ones you joined',
                        onTap: () {
                          Navigator.of(context).push(
                            AppPageRoute(
                              builder: (_) => const DrawsMenuScreen(),
                            ),
                          );
                        },
                      ),

                    if (ReleaseFeatures.canUseShopping ||
                        ReleaseFeatures.canOpenPublicWebsite) ...[
                      WaSectionHeader(context.l10n.shoppingRewards),
                      WaToolsListTile(
                        icon: Icons.receipt_long_outlined,
                        title: 'My Orders & Bookings',
                        subtitle:
                            'Orders, appointments, and stays in one place',
                        onTap: () {
                          Navigator.of(context).push(
                            AppPageRoute(
                              builder: (_) =>
                                  const OrdersListScreen(isBusinessView: false),
                            ),
                          );
                        },
                      ),
                      if (ReleaseFeatures.canUseShopping) ...[
                        WaToolsListTile(
                          icon: Icons.card_giftcard_outlined,
                          title: context.l10n.myRewardCards,
                          subtitle: context.l10n.myRewardCardsSubtitle,
                          onTap: () {
                            Navigator.of(context).push(
                              AppPageRoute(
                                builder: (_) => CustomerLoyaltyHomeScreen(),
                              ),
                            );
                          },
                        ),
                        WaToolsListTile(
                          icon: Icons.payment_outlined,
                          title: 'Payments',
                          subtitle: 'Saved cards, payment history, and refunds',
                          onTap: () {
                            Navigator.of(context).push(
                              AppPageRoute(
                                builder: (_) =>
                                    const CustomerPaymentCenterScreen(),
                              ),
                            );
                          },
                        ),
                        if (ReleaseFeatures.canUseShopping)
                          WaToolsListTile(
                            icon: Icons.menu_book_outlined,
                            title: 'Customer guide',
                            subtitle:
                                'How to browse, order, track, and claim stamp rewards',
                            onTap: () => showCustomerAppGuide(context),
                          ),
                      ],
                    ],

                    if (ReleaseFeatures.canUseWorkplace) ...[
                      WaSectionHeader(context.l10n.workplace),
                      WaToolsListTile(
                        icon: Icons.work_outline,
                        title: context.l10n.workplace,
                        subtitle:
                            '${context.l10n.employeeInvitations}, ${context.l10n.workplaceCheckIn}, ${context.l10n.companyEmployeeCard}',
                        showBadge: _pendingInvitationCount > 0,
                        onTap: () async {
                          await Navigator.of(context).push(
                            AppPageRoute(
                              builder: (_) => const WorkplaceScreen(),
                            ),
                          );
                          _loadPendingInvitations();
                        },
                      ),
                    ],

                    WaSectionHeader('Manage your account'),
                    WaToolsListTile(
                      icon: Icons.person_outline,
                      title: context.l10n.editProfile,
                      subtitle: context.l10n.editProfileSubtitle,
                      onTap: () {
                        final profileProvider = Provider.of<ProfileProvider>(
                          context,
                          listen: false,
                        );
                        profileProvider.setEditingProfile(true);
                        Navigator.of(context).pushReplacement(
                          AppPageRoute(
                            builder: (_) => MainShell(currentPage: 'My Card'),
                          ),
                        );
                      },
                    ),
                    WaToolsListTile(
                      icon: Icons.alternate_email,
                      title: context.l10n.username,
                      subtitle:
                          profile.username != null &&
                              profile.username!.isNotEmpty
                          ? '@${profile.username}'
                          : context.l10n.setUsernameSubtitle,
                      onTap: () {
                        Navigator.of(context).push(
                          AppPageRoute(builder: (_) => SetUsernameScreen()),
                        );
                      },
                    ),
                    WaToolsListTile(
                      icon: profile.isPublic
                          ? Icons.public_outlined
                          : Icons.lock_outline,
                      title: context.l10n.publicProfile,
                      subtitle: profile.isPublic
                          ? context.l10n.publicProfileOn
                          : context.l10n.publicProfileOff,
                      trailing: _updatingVisibility
                          ? SizedBox(
                              width: 24,
                              height: 24,
                              child: Padding(
                                padding: EdgeInsets.all(2),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : Switch.adaptive(
                              value: profile.isPublic,
                              activeTrackColor: WaUi.buttonDark,
                              activeThumbColor: Colors.white,
                              onChanged: _toggleProfileVisibility,
                            ),
                    ),
                    if (CallerIdService.isFeatureEnabled)
                      WaToolsListTile(
                        icon: Icons.call_outlined,
                        title: context.l10n.callerIdTitle,
                        subtitle: context.l10n.callerIdSubtitle,
                        onTap: () {
                          Navigator.of(context).push(
                            AppPageRoute(
                              builder: (_) => const CallerIdSetupScreen(),
                            ),
                          );
                        },
                      ),
                    WaToolsListTile(
                      icon: Icons.mark_email_unread_outlined,
                      title: context.l10n.invitations,
                      subtitle: context.l10n.invitationsSubtitle,
                      onTap: () {
                        Navigator.of(context).push(
                          AppPageRoute(
                            builder: (_) => const InvitationsHomeScreen(),
                          ),
                        );
                      },
                    ),
                    WaToolsListTile(
                      icon: Icons.devices_outlined,
                      title: context.l10n.linkedDevices,
                      subtitle: context.l10n.linkedDevicesSubtitle,
                      onTap: () {
                        Navigator.of(context).push(
                          AppPageRoute(builder: (_) => LinkedDevicesScreen()),
                        );
                      },
                    ),
                    WaToolsListTile(
                      icon: Icons.switch_account_outlined,
                      title: context.l10n.accounts,
                      subtitle:
                          Provider.of<AuthProvider>(context).hasMultipleAccounts
                          ? context.l10n.accountsSwitchSubtitle(
                              Provider.of<AuthProvider>(
                                context,
                              ).accounts.length,
                            )
                          : context.l10n.accountsSubtitle,
                      onTap: () => AccountSwitcherSheet.show(context),
                    ),
                    WaToolsListTile(
                      icon: Icons.language,
                      title: context.l10n.appLanguage,
                      subtitle: languageSubtitle,
                      onTap: () {
                        Navigator.of(context).push(
                          AppPageRoute(builder: (_) => AppLanguageScreen()),
                        );
                      },
                    ),

                    const WaToolsDivider(),
                    WaToolsListTile(
                      icon: Icons.help_outline,
                      title: context.l10n.helpFaqs,
                      subtitle: context.l10n.helpFaqsSubtitle,
                      onTap: () {
                        Navigator.of(context).push(
                          AppPageRoute(
                            builder: (_) => const HelpCenterScreen(),
                          ),
                        );
                      },
                    ),
                    WaToolsListTile(
                      icon: Icons.feedback_outlined,
                      title: context.l10n.sendFeedback,
                      subtitle: context.l10n.sendFeedbackSubtitle,
                      onTap: () {
                        FeedbackDialog.show(
                          context,
                          onSubmitted: () {
                            showAppToast(
                              context,
                              context
                                  .l10n
                                  .thankYouFeedbackSubmissionsAreMockOnly,
                              kind: AppToastKind.info,
                            );
                          },
                        );
                      },
                    ),
                    WaToolsListTile(
                      icon: Icons.logout,
                      title: context.l10n.logOut,
                      subtitle: context.l10n.logOutSubtitle,
                      titleColor: Colors.redAccent,
                      onTap: () => _handleLogout(context),
                    ),

                    SizedBox(height: 24),
                    Center(
                      child: Text(
                        context.l10n.barqodyV100,
                        style: WaUi.bodyMedium,
                      ),
                    ),
                    SizedBox(height: 70),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
