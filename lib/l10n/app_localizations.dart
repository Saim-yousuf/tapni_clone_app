import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_af.dart';
import 'app_localizations_ar.dart';
import 'app_localizations_az.dart';
import 'app_localizations_be.dart';
import 'app_localizations_bg.dart';
import 'app_localizations_bn.dart';
import 'app_localizations_ca.dart';
import 'app_localizations_cs.dart';
import 'app_localizations_da.dart';
import 'app_localizations_de.dart';
import 'app_localizations_el.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_et.dart';
import 'app_localizations_fa.dart';
import 'app_localizations_fi.dart';
import 'app_localizations_fil.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ga.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_ha.dart';
import 'app_localizations_he.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_hr.dart';
import 'app_localizations_hu.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ka.dart';
import 'app_localizations_kk.dart';
import 'app_localizations_kn.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_ky.dart';
import 'app_localizations_lo.dart';
import 'app_localizations_lt.dart';
import 'app_localizations_lv.dart';
import 'app_localizations_mk.dart';
import 'app_localizations_ml.dart';
import 'app_localizations_mr.dart';
import 'app_localizations_ms.dart';
import 'app_localizations_nb.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pa.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_ps.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ro.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_rw.dart';
import 'app_localizations_si.dart';
import 'app_localizations_sk.dart';
import 'app_localizations_sl.dart';
import 'app_localizations_sq.dart';
import 'app_localizations_sr.dart';
import 'app_localizations_sv.dart';
import 'app_localizations_sw.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';
import 'app_localizations_th.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_uk.dart';
import 'app_localizations_ur.dart';
import 'app_localizations_uz.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';
import 'app_localizations_zu.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('af'),
    Locale('ar'),
    Locale('az'),
    Locale('be'),
    Locale('be', 'BY'),
    Locale('bg'),
    Locale('bn'),
    Locale('ca'),
    Locale('cs'),
    Locale('da'),
    Locale('de'),
    Locale('el'),
    Locale('en'),
    Locale('es'),
    Locale('et'),
    Locale('fa'),
    Locale('fi'),
    Locale('fil'),
    Locale('fr'),
    Locale('ga'),
    Locale('gu'),
    Locale('ha'),
    Locale('he'),
    Locale('hi'),
    Locale('hr'),
    Locale('hu'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('ka'),
    Locale('kk'),
    Locale('kn'),
    Locale('ko'),
    Locale('ky'),
    Locale('ky', 'KG'),
    Locale('lo'),
    Locale('lt'),
    Locale('lv'),
    Locale('mk'),
    Locale('ml'),
    Locale('mr'),
    Locale('ms'),
    Locale('nb'),
    Locale('nl'),
    Locale('pa'),
    Locale('pl'),
    Locale('ps'),
    Locale('ps', 'AF'),
    Locale('pt'),
    Locale('pt', 'BR'),
    Locale('pt', 'PT'),
    Locale('ro'),
    Locale('ru'),
    Locale('rw'),
    Locale('rw', 'RW'),
    Locale('si'),
    Locale('si', 'LK'),
    Locale('sk'),
    Locale('sl'),
    Locale('sq'),
    Locale('sr'),
    Locale('sv'),
    Locale('sw'),
    Locale('ta'),
    Locale('te'),
    Locale('th'),
    Locale('tr'),
    Locale('uk'),
    Locale('ur'),
    Locale('uz'),
    Locale('vi'),
    Locale('zh'),
    Locale('zh', 'CN'),
    Locale('zh', 'HK'),
    Locale('zh', 'TW'),
    Locale('zu'),
  ];

  /// Application title
  ///
  /// In en, this message translates to:
  /// **'BarQody'**
  String get appTitle;

  /// No description provided for @tools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get tools;

  /// No description provided for @accountSettings.
  ///
  /// In en, this message translates to:
  /// **'Account settings'**
  String get accountSettings;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @forYou.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get forYou;

  /// No description provided for @yourProfile.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get yourProfile;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @editProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your personal card: name, photo and bio'**
  String get editProfileSubtitle;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @setUsernameSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set your unique profile username'**
  String get setUsernameSubtitle;

  /// No description provided for @socialLinks.
  ///
  /// In en, this message translates to:
  /// **'Social Links'**
  String get socialLinks;

  /// No description provided for @socialLinksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add Instagram, WhatsApp, website and more'**
  String get socialLinksSubtitle;

  /// No description provided for @publicProfile.
  ///
  /// In en, this message translates to:
  /// **'Public profile'**
  String get publicProfile;

  /// No description provided for @publicProfileOn.
  ///
  /// In en, this message translates to:
  /// **'Anyone can find and view your profile'**
  String get publicProfileOn;

  /// No description provided for @publicProfileOff.
  ///
  /// In en, this message translates to:
  /// **'Only people you approve can see your links and details'**
  String get publicProfileOff;

  /// No description provided for @shareQr.
  ///
  /// In en, this message translates to:
  /// **'Share My QR Code'**
  String get shareQr;

  /// No description provided for @shareQrSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Let others scan your digital business card'**
  String get shareQrSubtitle;

  /// No description provided for @shoppingRewards.
  ///
  /// In en, this message translates to:
  /// **'Shopping & rewards'**
  String get shoppingRewards;

  /// No description provided for @myOrders.
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get myOrders;

  /// No description provided for @myOrdersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track orders you placed from shops'**
  String get myOrdersSubtitle;

  /// No description provided for @myRewardCards.
  ///
  /// In en, this message translates to:
  /// **'My Reward Cards'**
  String get myRewardCards;

  /// No description provided for @myRewardCardsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View stamps and points from loyalty programs'**
  String get myRewardCardsSubtitle;

  /// No description provided for @workplace.
  ///
  /// In en, this message translates to:
  /// **'Workplace'**
  String get workplace;

  /// No description provided for @employeeInvitations.
  ///
  /// In en, this message translates to:
  /// **'Employee Invitations'**
  String get employeeInvitations;

  /// No description provided for @employeeInvitationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Accept or decline team invitations from businesses'**
  String get employeeInvitationsSubtitle;

  /// No description provided for @workplaceCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Workplace Check-In'**
  String get workplaceCheckIn;

  /// No description provided for @workplaceCheckInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clock in and out at your job with location'**
  String get workplaceCheckInSubtitle;

  /// No description provided for @accountsAndDevices.
  ///
  /// In en, this message translates to:
  /// **'Accounts & devices'**
  String get accountsAndDevices;

  /// No description provided for @linkedDevices.
  ///
  /// In en, this message translates to:
  /// **'Linked devices'**
  String get linkedDevices;

  /// No description provided for @linkedDevicesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Link another phone like WhatsApp'**
  String get linkedDevicesSubtitle;

  /// No description provided for @accounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accounts;

  /// No description provided for @accountsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add or switch accounts'**
  String get accountsSubtitle;

  /// No description provided for @accountsSwitchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Switch between {count} accounts'**
  String accountsSwitchSubtitle(int count);

  /// No description provided for @helpAndAccount.
  ///
  /// In en, this message translates to:
  /// **'Help & account'**
  String get helpAndAccount;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLanguage;

  /// No description provided for @appLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Change the language used in the app'**
  String get appLanguageSubtitle;

  /// No description provided for @searchLanguage.
  ///
  /// In en, this message translates to:
  /// **'Search language'**
  String get searchLanguage;

  /// No description provided for @phoneLanguage.
  ///
  /// In en, this message translates to:
  /// **'Phone\'s language'**
  String get phoneLanguage;

  /// No description provided for @languageUpdated.
  ///
  /// In en, this message translates to:
  /// **'Language updated'**
  String get languageUpdated;

  /// No description provided for @helpFaqs.
  ///
  /// In en, this message translates to:
  /// **'Help & FAQs'**
  String get helpFaqs;

  /// No description provided for @helpFaqsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Answers to common questions'**
  String get helpFaqsSubtitle;

  /// No description provided for @sendFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send Feedback'**
  String get sendFeedback;

  /// No description provided for @sendFeedbackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Report a bug or suggest a new feature'**
  String get sendFeedbackSubtitle;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logOut;

  /// No description provided for @logOutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of this session'**
  String get logOutSubtitle;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @str.
  ///
  /// In en, this message translates to:
  /// **'بطاقة أعمال الرقمية'**
  String get str;

  /// No description provided for @readOnly.
  ///
  /// In en, this message translates to:
  /// **'(Read only)'**
  String get readOnly;

  /// No description provided for @n1Point100PKRExampleRule.
  ///
  /// In en, this message translates to:
  /// **'1 Point = 100 PKR (example rule)'**
  String get n1Point100PKRExampleRule;

  /// No description provided for @n10StampsRequired.
  ///
  /// In en, this message translates to:
  /// **'10 Stamps Required'**
  String get n10StampsRequired;

  /// No description provided for @n123MainStCity.
  ///
  /// In en, this message translates to:
  /// **'123 Main St, City'**
  String get n123MainStCity;

  /// No description provided for @n2DaysAgo.
  ///
  /// In en, this message translates to:
  /// **'2 Days Ago'**
  String get n2DaysAgo;

  /// No description provided for @n330CharactersLettersNumbersUnderscoresAndHyphensOnly.
  ///
  /// In en, this message translates to:
  /// **'3–30 characters. Letters, numbers, underscores and hyphens only.'**
  String get n330CharactersLettersNumbersUnderscoresAndHyphensOnly;

  /// No description provided for @aabbccdd.
  ///
  /// In en, this message translates to:
  /// **'AABBCCDD'**
  String get aabbccdd;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @accessRESTRICTED.
  ///
  /// In en, this message translates to:
  /// **'ACCESS RESTRICTED'**
  String get accessRESTRICTED;

  /// No description provided for @accountIBANAddAccountNumberHere.
  ///
  /// In en, this message translates to:
  /// **'Account / IBAN: Add account number here'**
  String get accountIBANAddAccountNumberHere;

  /// No description provided for @accountTitleTapni.
  ///
  /// In en, this message translates to:
  /// **'Account Title: Tapni'**
  String get accountTitleTapni;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @active2.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE'**
  String get active2;

  /// No description provided for @activeCARD.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE CARD'**
  String get activeCARD;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @addANote.
  ///
  /// In en, this message translates to:
  /// **'Add a note...'**
  String get addANote;

  /// No description provided for @addAccount.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get addAccount;

  /// No description provided for @addAtLeastOneCategoryFirst.
  ///
  /// In en, this message translates to:
  /// **'Add at least one section before adding products.'**
  String get addAtLeastOneCategoryFirst;

  /// No description provided for @addCategoriesInDisplayOrderEGFastFoodThenDesi.
  ///
  /// In en, this message translates to:
  /// **'Add categories in display order (e.g. Fast Food, then Desi)'**
  String get addCategoriesInDisplayOrderEGFastFoodThenDesi;

  /// No description provided for @addCategoriesInYourCatalogSettingsFirst.
  ///
  /// In en, this message translates to:
  /// **'Add categories in your catalog settings first.'**
  String get addCategoriesInYourCatalogSettingsFirst;

  /// No description provided for @addContact.
  ///
  /// In en, this message translates to:
  /// **'Add contact'**
  String get addContact;

  /// No description provided for @addLink.
  ///
  /// In en, this message translates to:
  /// **'Add Link'**
  String get addLink;

  /// No description provided for @addLinksToYourProfileBelow.
  ///
  /// In en, this message translates to:
  /// **'Add links to your profile below'**
  String get addLinksToYourProfileBelow;

  /// No description provided for @addLinksToYourProfileFirstThenEnableThemHere.
  ///
  /// In en, this message translates to:
  /// **'Add links to your profile first, then enable them here.'**
  String get addLinksToYourProfileFirstThenEnableThemHere;

  /// No description provided for @addLogo.
  ///
  /// In en, this message translates to:
  /// **'Add Logo'**
  String get addLogo;

  /// No description provided for @addPoints.
  ///
  /// In en, this message translates to:
  /// **'Add Points'**
  String get addPoints;

  /// No description provided for @addProgram.
  ///
  /// In en, this message translates to:
  /// **'Add Program'**
  String get addProgram;

  /// No description provided for @addStamp.
  ///
  /// In en, this message translates to:
  /// **'Add Stamp'**
  String get addStamp;

  /// No description provided for @addToGoogleWallet.
  ///
  /// In en, this message translates to:
  /// **'Add to Google Wallet'**
  String get addToGoogleWallet;

  /// No description provided for @addToAppleWallet.
  ///
  /// In en, this message translates to:
  /// **'Add to Apple Wallet'**
  String get addToAppleWallet;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @ai.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get ai;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @allCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'All caught up!'**
  String get allCaughtUp;

  /// No description provided for @allNotificationsMarkedAsRead.
  ///
  /// In en, this message translates to:
  /// **'All notifications marked as read!'**
  String get allNotificationsMarkedAsRead;

  /// No description provided for @allowCamera.
  ///
  /// In en, this message translates to:
  /// **'Allow camera'**
  String get allowCamera;

  /// No description provided for @allowThisDeviceToAccessYourBarqodyAccountYouCanRemoveItAnytimeFromLinkedDevices.
  ///
  /// In en, this message translates to:
  /// **'Allow this device to access your Barqody account? You can remove it anytime from Linked devices.'**
  String
  get allowThisDeviceToAccessYourBarqodyAccountYouCanRemoveItAnytimeFromLinkedDevices;

  /// No description provided for @alreadyHaveAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAnAccount;

  /// No description provided for @analyticsDashboard.
  ///
  /// In en, this message translates to:
  /// **'Analytics Dashboard'**
  String get analyticsDashboard;

  /// No description provided for @anySpecialRequests.
  ///
  /// In en, this message translates to:
  /// **'Any special requests...'**
  String get anySpecialRequests;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @applyDesign.
  ///
  /// In en, this message translates to:
  /// **'Apply Design'**
  String get applyDesign;

  /// No description provided for @applyTemplate.
  ///
  /// In en, this message translates to:
  /// **'Apply Template'**
  String get applyTemplate;

  /// No description provided for @ascending.
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get ascending;

  /// No description provided for @askYourBusinessToScanYourQRAndAddYouAsAnEmployee.
  ///
  /// In en, this message translates to:
  /// **'Ask your business to scan your QR and add you as an employee'**
  String get askYourBusinessToScanYourQRAndAddYouAsAnEmployee;

  /// No description provided for @assignCategory.
  ///
  /// In en, this message translates to:
  /// **'Assign Category'**
  String get assignCategory;

  /// No description provided for @assignedPrograms.
  ///
  /// In en, this message translates to:
  /// **'Assigned Programs'**
  String get assignedPrograms;

  /// No description provided for @atLeast6Characters.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters'**
  String get atLeast6Characters;

  /// No description provided for @attendanceCompletedForToday.
  ///
  /// In en, this message translates to:
  /// **'Attendance completed for today'**
  String get attendanceCompletedForToday;

  /// No description provided for @availableSlots.
  ///
  /// In en, this message translates to:
  /// **'Available slots'**
  String get availableSlots;

  /// No description provided for @background.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get background;

  /// No description provided for @backgroundColor.
  ///
  /// In en, this message translates to:
  /// **'Background color'**
  String get backgroundColor;

  /// No description provided for @bankAccount.
  ///
  /// In en, this message translates to:
  /// **'Bank Account'**
  String get bankAccount;

  /// No description provided for @bankDetails.
  ///
  /// In en, this message translates to:
  /// **'Bank Details'**
  String get bankDetails;

  /// No description provided for @bankAddBankNameHere.
  ///
  /// In en, this message translates to:
  /// **'Bank: Add bank name here'**
  String get bankAddBankNameHere;

  /// No description provided for @barqody.
  ///
  /// In en, this message translates to:
  /// **'Barqody'**
  String get barqody;

  /// No description provided for @barqodyV100.
  ///
  /// In en, this message translates to:
  /// **'Barqody'**
  String get barqodyV100;

  /// No description provided for @bestValue.
  ///
  /// In en, this message translates to:
  /// **'Best value'**
  String get bestValue;

  /// No description provided for @billAmount.
  ///
  /// In en, this message translates to:
  /// **'Bill Amount'**
  String get billAmount;

  /// No description provided for @bio.
  ///
  /// In en, this message translates to:
  /// **'BIO'**
  String get bio;

  /// No description provided for @bio2.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get bio2;

  /// No description provided for @book.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get book;

  /// No description provided for @bookingDate.
  ///
  /// In en, this message translates to:
  /// **'Booking date'**
  String get bookingDate;

  /// No description provided for @bookingSchedule.
  ///
  /// In en, this message translates to:
  /// **'Booking schedule'**
  String get bookingSchedule;

  /// No description provided for @bookingTime.
  ///
  /// In en, this message translates to:
  /// **'Booking time'**
  String get bookingTime;

  /// No description provided for @business.
  ///
  /// In en, this message translates to:
  /// **'BUSINESS'**
  String get business;

  /// No description provided for @businessCategory.
  ///
  /// In en, this message translates to:
  /// **'Business Category'**
  String get businessCategory;

  /// No description provided for @businessDetails.
  ///
  /// In en, this message translates to:
  /// **'Business Details'**
  String get businessDetails;

  /// No description provided for @businessName.
  ///
  /// In en, this message translates to:
  /// **'Business Name'**
  String get businessName;

  /// No description provided for @businessOptions.
  ///
  /// In en, this message translates to:
  /// **'Business options'**
  String get businessOptions;

  /// No description provided for @businessPrograms.
  ///
  /// In en, this message translates to:
  /// **'Business Programs'**
  String get businessPrograms;

  /// No description provided for @businessUsersOnly.
  ///
  /// In en, this message translates to:
  /// **'Business Users Only'**
  String get businessUsersOnly;

  /// No description provided for @bySigningUpYouAgreeToOurTermsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'By signing up, you agree to our Terms and Conditions.'**
  String get bySigningUpYouAgreeToOurTermsAndConditions;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @cameraPermissionIsRequiredToScan.
  ///
  /// In en, this message translates to:
  /// **'Camera permission is required to scan.'**
  String get cameraPermissionIsRequiredToScan;

  /// No description provided for @cancelAnytime.
  ///
  /// In en, this message translates to:
  /// **'Cancel anytime.'**
  String get cancelAnytime;

  /// No description provided for @cancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel Order'**
  String get cancelOrder;

  /// No description provided for @captureNewContact.
  ///
  /// In en, this message translates to:
  /// **'Capture New Contact'**
  String get captureNewContact;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category *'**
  String get category;

  /// No description provided for @categoryAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'Category already exists'**
  String get categoryAlreadyExists;

  /// No description provided for @categoryName.
  ///
  /// In en, this message translates to:
  /// **'Category Name'**
  String get categoryName;

  /// No description provided for @checkIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get checkIn;

  /// No description provided for @checkOut.
  ///
  /// In en, this message translates to:
  /// **'Check out'**
  String get checkOut;

  /// No description provided for @chooseAUniqueUsernameForYourProfileLink.
  ///
  /// In en, this message translates to:
  /// **'Choose a unique username for your profile link.'**
  String get chooseAUniqueUsernameForYourProfileLink;

  /// No description provided for @choosePlan.
  ///
  /// In en, this message translates to:
  /// **'Choose Plan'**
  String get choosePlan;

  /// No description provided for @chooseTemplate.
  ///
  /// In en, this message translates to:
  /// **'Choose Template'**
  String get chooseTemplate;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @codeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get codeCopied;

  /// No description provided for @commingSoon.
  ///
  /// In en, this message translates to:
  /// **'Comming Soon'**
  String get commingSoon;

  /// No description provided for @company.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get company;

  /// No description provided for @companyEmployeeCard.
  ///
  /// In en, this message translates to:
  /// **'Company Employee Card'**
  String get companyEmployeeCard;

  /// No description provided for @companyInc.
  ///
  /// In en, this message translates to:
  /// **'Company Inc.'**
  String get companyInc;

  /// No description provided for @completeTheseSteps.
  ///
  /// In en, this message translates to:
  /// **'Complete these steps'**
  String get completeTheseSteps;

  /// No description provided for @confirmAddPoints.
  ///
  /// In en, this message translates to:
  /// **'Confirm & Add Points'**
  String get confirmAddPoints;

  /// No description provided for @confirmBooking.
  ///
  /// In en, this message translates to:
  /// **'Confirm Booking'**
  String get confirmBooking;

  /// No description provided for @confirmLocation.
  ///
  /// In en, this message translates to:
  /// **'Confirm Location'**
  String get confirmLocation;

  /// No description provided for @confirmRedemption.
  ///
  /// In en, this message translates to:
  /// **'Confirm Redemption'**
  String get confirmRedemption;

  /// No description provided for @connectedAccounts.
  ///
  /// In en, this message translates to:
  /// **'Connected Accounts'**
  String get connectedAccounts;

  /// No description provided for @contactAddedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Contact added successfully!'**
  String get contactAddedSuccessfully;

  /// No description provided for @contactCard.
  ///
  /// In en, this message translates to:
  /// **'Contact card'**
  String get contactCard;

  /// No description provided for @contactExchangedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Contact exchanged successfully!'**
  String get contactExchangedSuccessfully;

  /// No description provided for @contactSource.
  ///
  /// In en, this message translates to:
  /// **'Contact Source'**
  String get contactSource;

  /// No description provided for @contactUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Contact updated successfully!'**
  String get contactUpdatedSuccessfully;

  /// No description provided for @contacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get contacts;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @copyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get copyCode;

  /// No description provided for @couldNotGetLocationPleaseEnableGPSPermission.
  ///
  /// In en, this message translates to:
  /// **'Could not get location. Please enable GPS permission.'**
  String get couldNotGetLocationPleaseEnableGPSPermission;

  /// No description provided for @couldNotSwitchAccount.
  ///
  /// In en, this message translates to:
  /// **'Could not switch account'**
  String get couldNotSwitchAccount;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @createLoyaltyProgram.
  ///
  /// In en, this message translates to:
  /// **'Create Loyalty Program'**
  String get createLoyaltyProgram;

  /// No description provided for @createNewLink.
  ///
  /// In en, this message translates to:
  /// **'Create new link'**
  String get createNewLink;

  /// No description provided for @createProgram.
  ///
  /// In en, this message translates to:
  /// **'Create Program'**
  String get createProgram;

  /// No description provided for @createReward.
  ///
  /// In en, this message translates to:
  /// **'Create Reward'**
  String get createReward;

  /// No description provided for @createStampOrPointsRewardsForCustomers.
  ///
  /// In en, this message translates to:
  /// **'Create stamp or points rewards for customers'**
  String get createStampOrPointsRewardsForCustomers;

  /// No description provided for @createYourFirstCard.
  ///
  /// In en, this message translates to:
  /// **'Create your first card'**
  String get createYourFirstCard;

  /// No description provided for @createYourFirstRewardCardForCustomers.
  ///
  /// In en, this message translates to:
  /// **'Create your first reward card for customers'**
  String get createYourFirstRewardCardForCustomers;

  /// No description provided for @creationDate.
  ///
  /// In en, this message translates to:
  /// **'Creation Date'**
  String get creationDate;

  /// No description provided for @customImagesForStampedAndUnstampedSlotsDefaultsAreUsedIfNotSet.
  ///
  /// In en, this message translates to:
  /// **'Custom images for stamped and unstamped slots. Defaults are used if not set.'**
  String get customImagesForStampedAndUnstampedSlotsDefaultsAreUsedIfNotSet;

  /// No description provided for @customLink.
  ///
  /// In en, this message translates to:
  /// **'Custom link'**
  String get customLink;

  /// No description provided for @customerDetails.
  ///
  /// In en, this message translates to:
  /// **'Customer Details'**
  String get customerDetails;

  /// No description provided for @customerEnrolledSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Customer enrolled successfully'**
  String get customerEnrolledSuccessfully;

  /// No description provided for @customerIsNotEnrolledYet.
  ///
  /// In en, this message translates to:
  /// **'Customer is not enrolled yet'**
  String get customerIsNotEnrolledYet;

  /// No description provided for @customerNoShow.
  ///
  /// In en, this message translates to:
  /// **'Unattended'**
  String get customerNoShow;

  /// No description provided for @customerOrders.
  ///
  /// In en, this message translates to:
  /// **'Customer Orders'**
  String get customerOrders;

  /// No description provided for @customizeCardDesign.
  ///
  /// In en, this message translates to:
  /// **'Customize Card Design'**
  String get customizeCardDesign;

  /// No description provided for @customizeDesign.
  ///
  /// In en, this message translates to:
  /// **'Customize Design'**
  String get customizeDesign;

  /// No description provided for @customizeYourProfileUnlockPROTemplatesAndGetUnlimitedLeads.
  ///
  /// In en, this message translates to:
  /// **'Customize your profile, unlock PRO templates, and get unlimited leads.'**
  String get customizeYourProfileUnlockPROTemplatesAndGetUnlimitedLeads;

  /// No description provided for @customizeYourself.
  ///
  /// In en, this message translates to:
  /// **'Customize yourself'**
  String get customizeYourself;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @dateRange.
  ///
  /// In en, this message translates to:
  /// **'Date Range'**
  String get dateRange;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteCard.
  ///
  /// In en, this message translates to:
  /// **'Delete card?'**
  String get deleteCard;

  /// No description provided for @deleteCategory.
  ///
  /// In en, this message translates to:
  /// **'Delete Category'**
  String get deleteCategory;

  /// No description provided for @deleteContact.
  ///
  /// In en, this message translates to:
  /// **'Delete Contact'**
  String get deleteContact;

  /// No description provided for @deleteReward.
  ///
  /// In en, this message translates to:
  /// **'Delete Reward?'**
  String get deleteReward;

  /// No description provided for @descending.
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get descending;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionOptional;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @deviceLinked.
  ///
  /// In en, this message translates to:
  /// **'Device linked'**
  String get deviceLinked;

  /// No description provided for @deviceLoggedOut.
  ///
  /// In en, this message translates to:
  /// **'Device logged out'**
  String get deviceLoggedOut;

  /// No description provided for @deviceStatus.
  ///
  /// In en, this message translates to:
  /// **'Device status'**
  String get deviceStatus;

  /// No description provided for @digitalBusinessCard.
  ///
  /// In en, this message translates to:
  /// **'Digital Business Card'**
  String get digitalBusinessCard;

  /// No description provided for @digitalBUSINESSCard.
  ///
  /// In en, this message translates to:
  /// **'DIGITAL BUSINESS Card'**
  String get digitalBUSINESSCard;

  /// No description provided for @dontHaveAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAnAccount;

  /// No description provided for @eGFastFood.
  ///
  /// In en, this message translates to:
  /// **'e.g. Fast Food'**
  String get eGFastFood;

  /// No description provided for @eGNoSugarExtraHot.
  ///
  /// In en, this message translates to:
  /// **'e.g. No sugar, extra hot...'**
  String get eGNoSugarExtraHot;

  /// No description provided for @earned50Points.
  ///
  /// In en, this message translates to:
  /// **'Earned 50 Points'**
  String get earned50Points;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @editCard.
  ///
  /// In en, this message translates to:
  /// **'Edit card'**
  String get editCard;

  /// No description provided for @editDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit Details'**
  String get editDetails;

  /// No description provided for @editProfile2.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile2;

  /// No description provided for @editSettings.
  ///
  /// In en, this message translates to:
  /// **'Edit Settings'**
  String get editSettings;

  /// No description provided for @editYourProfileDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit your profile details'**
  String get editYourProfileDetails;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @emailPassword.
  ///
  /// In en, this message translates to:
  /// **'Email & password'**
  String get emailPassword;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// No description provided for @emailLoginOrScanQR.
  ///
  /// In en, this message translates to:
  /// **'Email login or scan QR'**
  String get emailLoginOrScanQR;

  /// No description provided for @employeeCard.
  ///
  /// In en, this message translates to:
  /// **'Employee Card'**
  String get employeeCard;

  /// No description provided for @employeeCARD.
  ///
  /// In en, this message translates to:
  /// **'EMPLOYEE CARD'**
  String get employeeCARD;

  /// No description provided for @employeeFacePhoto.
  ///
  /// In en, this message translates to:
  /// **'Employee Face Photo'**
  String get employeeFacePhoto;

  /// No description provided for @emptySlot.
  ///
  /// In en, this message translates to:
  /// **'Empty slot'**
  String get emptySlot;

  /// No description provided for @end.
  ///
  /// In en, this message translates to:
  /// **'END'**
  String get end;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get endDate;

  /// No description provided for @endHour.
  ///
  /// In en, this message translates to:
  /// **'End hour'**
  String get endHour;

  /// No description provided for @enrollCustomer.
  ///
  /// In en, this message translates to:
  /// **'Enroll Customer'**
  String get enrollCustomer;

  /// No description provided for @enterBillAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter bill amount'**
  String get enterBillAmount;

  /// No description provided for @enterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter code'**
  String get enterCode;

  /// No description provided for @enterCodeInstead.
  ///
  /// In en, this message translates to:
  /// **'Enter code instead'**
  String get enterCodeInstead;

  /// No description provided for @enterNetworkingContactDetailsBelow.
  ///
  /// In en, this message translates to:
  /// **'Enter networking contact details below.'**
  String get enterNetworkingContactDetailsBelow;

  /// No description provided for @enterYourName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get enterYourName;

  /// No description provided for @enterYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterYourPassword;

  /// No description provided for @eventBadge.
  ///
  /// In en, this message translates to:
  /// **'Event Badge'**
  String get eventBadge;

  /// No description provided for @exchangeContact.
  ///
  /// In en, this message translates to:
  /// **'Exchange Contact'**
  String get exchangeContact;

  /// No description provided for @exchangingContact.
  ///
  /// In en, this message translates to:
  /// **'Exchanging contact...'**
  String get exchangingContact;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// No description provided for @failedToUpdateContact.
  ///
  /// In en, this message translates to:
  /// **'Failed to update contact.'**
  String get failedToUpdateContact;

  /// No description provided for @filledSlot.
  ///
  /// In en, this message translates to:
  /// **'Filled slot'**
  String get filledSlot;

  /// No description provided for @filterContacts.
  ///
  /// In en, this message translates to:
  /// **'Filter contacts'**
  String get filterContacts;

  /// No description provided for @filterContacts2.
  ///
  /// In en, this message translates to:
  /// **'Filter Contacts'**
  String get filterContacts2;

  /// No description provided for @findPeopleOnBarQody.
  ///
  /// In en, this message translates to:
  /// **'Find people on BarQody'**
  String get findPeopleOnBarQody;

  /// No description provided for @findUser.
  ///
  /// In en, this message translates to:
  /// **'Find user'**
  String get findUser;

  /// No description provided for @findUser2.
  ///
  /// In en, this message translates to:
  /// **'Find User'**
  String get findUser2;

  /// No description provided for @findUsername.
  ///
  /// In en, this message translates to:
  /// **'Find username'**
  String get findUsername;

  /// No description provided for @forgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot?'**
  String get forgot;

  /// No description provided for @freeCoffee.
  ///
  /// In en, this message translates to:
  /// **'Free Coffee'**
  String get freeCoffee;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @go.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get go;

  /// No description provided for @goBusiness.
  ///
  /// In en, this message translates to:
  /// **'Go Business'**
  String get goBusiness;

  /// No description provided for @guest.
  ///
  /// In en, this message translates to:
  /// **'GUEST'**
  String get guest;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello,'**
  String get hello;

  /// No description provided for @helpCenterIsDisabledInThisUIDemo.
  ///
  /// In en, this message translates to:
  /// **'Help Center is disabled in this UI demo.'**
  String get helpCenterIsDisabledInThisUIDemo;

  /// No description provided for @hex.
  ///
  /// In en, this message translates to:
  /// **'Hex: #'**
  String get hex;

  /// No description provided for @holdTheQRCodeInsideTheFrameItScansAutomatically.
  ///
  /// In en, this message translates to:
  /// **'Hold the QR code inside the frame — it scans automatically.'**
  String get holdTheQRCodeInsideTheFrameItScansAutomatically;

  /// No description provided for @howDoYouWantToDesignThisCard.
  ///
  /// In en, this message translates to:
  /// **'How do you want to design this card?'**
  String get howDoYouWantToDesignThisCard;

  /// No description provided for @importContacts.
  ///
  /// In en, this message translates to:
  /// **'Import contacts'**
  String get importContacts;

  /// No description provided for @importContactsIsNotAvailableYet.
  ///
  /// In en, this message translates to:
  /// **'Import contacts is not available yet.'**
  String get importContactsIsNotAvailableYet;

  /// No description provided for @inLabel.
  ///
  /// In en, this message translates to:
  /// **'in'**
  String get inLabel;

  /// No description provided for @incomingOrders.
  ///
  /// In en, this message translates to:
  /// **'Incoming orders'**
  String get incomingOrders;

  /// No description provided for @invalidProfileURLScanAValidBarQodyCardOrQRCode.
  ///
  /// In en, this message translates to:
  /// **'Invalid profile URL. Scan a valid BarQody card or QR code.'**
  String get invalidProfileURLScanAValidBarQodyCardOrQRCode;

  /// No description provided for @invalidQRCodeUseABarqodyLinkQR.
  ///
  /// In en, this message translates to:
  /// **'Invalid QR code. Use a Barqody link QR.'**
  String get invalidQRCodeUseABarqodyLinkQR;

  /// No description provided for @inviteEmployeesSetShiftsAndTrackPresence.
  ///
  /// In en, this message translates to:
  /// **'Invite employees, set shifts and track presence'**
  String get inviteEmployeesSetShiftsAndTrackPresence;

  /// No description provided for @invitedYouToJoinAsEmployee.
  ///
  /// In en, this message translates to:
  /// **'Invited you to join as employee'**
  String get invitedYouToJoinAsEmployee;

  /// No description provided for @janeDoe.
  ///
  /// In en, this message translates to:
  /// **'Jane Doe'**
  String get janeDoe;

  /// No description provided for @janeCompanyCom.
  ///
  /// In en, this message translates to:
  /// **'jane@company.com'**
  String get janeCompanyCom;

  /// No description provided for @jobTitle.
  ///
  /// In en, this message translates to:
  /// **'Job Title'**
  String get jobTitle;

  /// No description provided for @johnDoe.
  ///
  /// In en, this message translates to:
  /// **'John Doe'**
  String get johnDoe;

  /// No description provided for @johnSmith.
  ///
  /// In en, this message translates to:
  /// **'John Smith'**
  String get johnSmith;

  /// No description provided for @johnEmailCom.
  ///
  /// In en, this message translates to:
  /// **'john@email.com'**
  String get johnEmailCom;

  /// No description provided for @joinedJan152026.
  ///
  /// In en, this message translates to:
  /// **'Joined: Jan 15, 2026'**
  String get joinedJan152026;

  /// No description provided for @jpg.
  ///
  /// In en, this message translates to:
  /// **'JPG'**
  String get jpg;

  /// No description provided for @keepYourAccountSafeOnlyScanQRCodesWhenYouWantToLinkADeviceYouTrust.
  ///
  /// In en, this message translates to:
  /// **'Keep your account safe. Only scan QR codes when you want to link a device you trust.'**
  String get keepYourAccountSafeOnlyScanQRCodesWhenYouWantToLinkADeviceYouTrust;

  /// No description provided for @label.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get label;

  /// No description provided for @lat.
  ///
  /// In en, this message translates to:
  /// **'Lat'**
  String get lat;

  /// No description provided for @letOthersPointTheirPhoneCameraToThisQRCodeToInstantlyViewYourNetworkingProfile.
  ///
  /// In en, this message translates to:
  /// **'Let others point their phone camera to this QR code to instantly view your networking profile.'**
  String
  get letOthersPointTheirPhoneCameraToThisQRCodeToInstantlyViewYourNetworkingProfile;

  /// No description provided for @link.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get link;

  /// No description provided for @linkADevice.
  ///
  /// In en, this message translates to:
  /// **'Link a device'**
  String get linkADevice;

  /// No description provided for @linkByQROnAnotherPhone.
  ///
  /// In en, this message translates to:
  /// **'Link by QR on another phone'**
  String get linkByQROnAnotherPhone;

  /// No description provided for @linkCopiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Link copied to clipboard'**
  String get linkCopiedToClipboard;

  /// No description provided for @linkSettings.
  ///
  /// In en, this message translates to:
  /// **'Link Settings'**
  String get linkSettings;

  /// No description provided for @linkSettings2.
  ///
  /// In en, this message translates to:
  /// **'Link settings'**
  String get linkSettings2;

  /// No description provided for @linkThisDevice.
  ///
  /// In en, this message translates to:
  /// **'Link this device?'**
  String get linkThisDevice;

  /// No description provided for @links.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get links;

  /// No description provided for @linksOnThisCard.
  ///
  /// In en, this message translates to:
  /// **'Links on this card'**
  String get linksOnThisCard;

  /// No description provided for @locationNotSetYet.
  ///
  /// In en, this message translates to:
  /// **'Location not set yet'**
  String get locationNotSetYet;

  /// No description provided for @locationPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Location permission required'**
  String get locationPermissionRequired;

  /// No description provided for @locationPermissionRequiredForAttendance.
  ///
  /// In en, this message translates to:
  /// **'Location permission required for attendance'**
  String get locationPermissionRequiredForAttendance;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get logIn;

  /// No description provided for @logInToManageYourDigitalCardAndNetwork.
  ///
  /// In en, this message translates to:
  /// **'Log in to manage your digital card and network.'**
  String get logInToManageYourDigitalCardAndNetwork;

  /// No description provided for @logInWithQRCode.
  ///
  /// In en, this message translates to:
  /// **'Log in with QR code'**
  String get logInWithQRCode;

  /// No description provided for @logOut2.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut2;

  /// No description provided for @logOutAll.
  ///
  /// In en, this message translates to:
  /// **'Log out all'**
  String get logOutAll;

  /// No description provided for @logOutDevice.
  ///
  /// In en, this message translates to:
  /// **'Log out device?'**
  String get logOutDevice;

  /// No description provided for @loyaltyPrograms.
  ///
  /// In en, this message translates to:
  /// **'Loyalty Programs'**
  String get loyaltyPrograms;

  /// No description provided for @manageCategories.
  ///
  /// In en, this message translates to:
  /// **'Manage categories'**
  String get manageCategories;

  /// No description provided for @manageContact.
  ///
  /// In en, this message translates to:
  /// **'Manage contact'**
  String get manageContact;

  /// No description provided for @manageEmployees.
  ///
  /// In en, this message translates to:
  /// **'Manage Employees'**
  String get manageEmployees;

  /// No description provided for @manageYourPersonalDetailsOtherPreferences.
  ///
  /// In en, this message translates to:
  /// **'Manage your personal details & other preferences'**
  String get manageYourPersonalDetailsOtherPreferences;

  /// No description provided for @markCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark Completed'**
  String get markCompleted;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// No description provided for @myCards.
  ///
  /// In en, this message translates to:
  /// **'My Cards'**
  String get myCards;

  /// No description provided for @myLocation.
  ///
  /// In en, this message translates to:
  /// **'My Location'**
  String get myLocation;

  /// No description provided for @myRewards.
  ///
  /// In en, this message translates to:
  /// **'My Rewards'**
  String get myRewards;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @name2.
  ///
  /// In en, this message translates to:
  /// **'NAME'**
  String get name2;

  /// No description provided for @nameIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameIsRequired;

  /// No description provided for @nameCompanyCom.
  ///
  /// In en, this message translates to:
  /// **'name@company.com'**
  String get nameCompanyCom;

  /// No description provided for @newCard.
  ///
  /// In en, this message translates to:
  /// **'New Card'**
  String get newCard;

  /// No description provided for @newCard2.
  ///
  /// In en, this message translates to:
  /// **'New card'**
  String get newCard2;

  /// No description provided for @newCategory.
  ///
  /// In en, this message translates to:
  /// **'New Category'**
  String get newCategory;

  /// No description provided for @newReward.
  ///
  /// In en, this message translates to:
  /// **'New Reward'**
  String get newReward;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @nextCard.
  ///
  /// In en, this message translates to:
  /// **'Next card'**
  String get nextCard;

  /// No description provided for @noActiveLinksConnectedYet.
  ///
  /// In en, this message translates to:
  /// **'No active links connected yet'**
  String get noActiveLinksConnectedYet;

  /// No description provided for @noActiveRewardProgramsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No active reward programs available.'**
  String get noActiveRewardProgramsAvailable;

  /// No description provided for @noEmployeeCardsYet.
  ///
  /// In en, this message translates to:
  /// **'No employee cards yet'**
  String get noEmployeeCardsYet;

  /// No description provided for @noEmployeesAdded.
  ///
  /// In en, this message translates to:
  /// **'No employees added'**
  String get noEmployeesAdded;

  /// No description provided for @noEmployeesYet.
  ///
  /// In en, this message translates to:
  /// **'No employees yet'**
  String get noEmployeesYet;

  /// No description provided for @noEmployerFound.
  ///
  /// In en, this message translates to:
  /// **'No employer found'**
  String get noEmployerFound;

  /// No description provided for @noItemsInThisCategory.
  ///
  /// In en, this message translates to:
  /// **'No items in this category.'**
  String get noItemsInThisCategory;

  /// No description provided for @noLinkTemplatesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No link templates available'**
  String get noLinkTemplatesAvailable;

  /// No description provided for @noNewNotificationsAtThisTime.
  ///
  /// In en, this message translates to:
  /// **'No new notifications at this time.'**
  String get noNewNotificationsAtThisTime;

  /// No description provided for @noOneHasViewedYourProfileYet.
  ///
  /// In en, this message translates to:
  /// **'No one has viewed your profile yet.'**
  String get noOneHasViewedYourProfileYet;

  /// No description provided for @noPendingInvitations.
  ///
  /// In en, this message translates to:
  /// **'No pending invitations'**
  String get noPendingInvitations;

  /// No description provided for @noProgramsAssignedYetAddProgramsBelow.
  ///
  /// In en, this message translates to:
  /// **'No programs assigned yet. Add programs below.'**
  String get noProgramsAssignedYetAddProgramsBelow;

  /// No description provided for @noQRCodeFoundInThisImage.
  ///
  /// In en, this message translates to:
  /// **'No QR code found in this image.'**
  String get noQRCodeFoundInThisImage;

  /// No description provided for @noRewardProgramsYet.
  ///
  /// In en, this message translates to:
  /// **'No reward programs yet'**
  String get noRewardProgramsYet;

  /// No description provided for @noSlotsAvailableOnThisDay.
  ///
  /// In en, this message translates to:
  /// **'No slots available on this day'**
  String get noSlotsAvailableOnThisDay;

  /// No description provided for @noUsersFound.
  ///
  /// In en, this message translates to:
  /// **'No users found'**
  String get noUsersFound;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @notAvailableOnYourCurrentPlan.
  ///
  /// In en, this message translates to:
  /// **'Not available on your current plan'**
  String get notAvailableOnYourCurrentPlan;

  /// No description provided for @notCheckedInYet.
  ///
  /// In en, this message translates to:
  /// **'Not checked in yet'**
  String get notCheckedInYet;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get notesOptional;

  /// No description provided for @notificationCleared.
  ///
  /// In en, this message translates to:
  /// **'Notification cleared'**
  String get notificationCleared;

  /// No description provided for @onlyCoverProfilePhotoNameAndBioAreEditableHere.
  ///
  /// In en, this message translates to:
  /// **'Only cover, profile photo, name and bio are editable here.'**
  String get onlyCoverProfilePhotoNameAndBioAreEditableHere;

  /// No description provided for @onlyEnabledLinksShowWhenSomeoneScansThisCard.
  ///
  /// In en, this message translates to:
  /// **'Only enabled links show when someone scans this card.'**
  String get onlyEnabledLinksShowWhenSomeoneScansThisCard;

  /// No description provided for @onlyPublicProfilesAreShown.
  ///
  /// In en, this message translates to:
  /// **'Private profiles stay locked until they accept your request'**
  String get onlyPublicProfilesAreShown;

  /// No description provided for @onlyThisPhoneIsUsingYourAccountRightNow.
  ///
  /// In en, this message translates to:
  /// **'Only this phone is using your account right now.'**
  String get onlyThisPhoneIsUsingYourAccountRightNow;

  /// No description provided for @orCONTINUEWITH.
  ///
  /// In en, this message translates to:
  /// **'OR CONTINUE WITH'**
  String get orCONTINUEWITH;

  /// No description provided for @order.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get order;

  /// No description provided for @orderDetails.
  ///
  /// In en, this message translates to:
  /// **'Order Details'**
  String get orderDetails;

  /// No description provided for @orderID.
  ///
  /// In en, this message translates to:
  /// **'Order ID'**
  String get orderID;

  /// No description provided for @orderNotFound.
  ///
  /// In en, this message translates to:
  /// **'Order not found'**
  String get orderNotFound;

  /// No description provided for @orders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get orders;

  /// No description provided for @paperCard.
  ///
  /// In en, this message translates to:
  /// **'Paper Card'**
  String get paperCard;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @payMonthByMonth.
  ///
  /// In en, this message translates to:
  /// **'Pay month by month'**
  String get payMonthByMonth;

  /// No description provided for @pendingACCEPTANCE.
  ///
  /// In en, this message translates to:
  /// **'PENDING ACCEPTANCE'**
  String get pendingACCEPTANCE;

  /// No description provided for @performanceOverview.
  ///
  /// In en, this message translates to:
  /// **'Performance Overview'**
  String get performanceOverview;

  /// No description provided for @personalDetails.
  ///
  /// In en, this message translates to:
  /// **'Personal Details'**
  String get personalDetails;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// No description provided for @pickAReadyMadeColorThemeQuickAndClean.
  ///
  /// In en, this message translates to:
  /// **'Pick a ready-made color theme. Quick and clean.'**
  String get pickAReadyMadeColorThemeQuickAndClean;

  /// No description provided for @pickColor.
  ///
  /// In en, this message translates to:
  /// **'Pick Color'**
  String get pickColor;

  /// No description provided for @pickOnMap.
  ///
  /// In en, this message translates to:
  /// **'Pick on Map'**
  String get pickOnMap;

  /// No description provided for @placeOrder.
  ///
  /// In en, this message translates to:
  /// **'Place Order'**
  String get placeOrder;

  /// No description provided for @planExpired.
  ///
  /// In en, this message translates to:
  /// **'Plan Expired'**
  String get planExpired;

  /// No description provided for @pleaseEnterBusinessDetailsToContinue.
  ///
  /// In en, this message translates to:
  /// **'Please enter business details to continue'**
  String get pleaseEnterBusinessDetailsToContinue;

  /// No description provided for @pleaseEnterItemName.
  ///
  /// In en, this message translates to:
  /// **'Please enter item name'**
  String get pleaseEnterItemName;

  /// No description provided for @pleaseProvideYourBusinessDetailsBeforeUpgrading.
  ///
  /// In en, this message translates to:
  /// **'Please provide your business details before upgrading.'**
  String get pleaseProvideYourBusinessDetailsBeforeUpgrading;

  /// No description provided for @pleaseSelectACategory.
  ///
  /// In en, this message translates to:
  /// **'Please select a category'**
  String get pleaseSelectACategory;

  /// No description provided for @pleaseSelectATimeSlot.
  ///
  /// In en, this message translates to:
  /// **'Please select a time slot'**
  String get pleaseSelectATimeSlot;

  /// No description provided for @pleaseSetWorkLocationFirst.
  ///
  /// In en, this message translates to:
  /// **'Please set work location first'**
  String get pleaseSetWorkLocationFirst;

  /// No description provided for @png.
  ///
  /// In en, this message translates to:
  /// **'PNG'**
  String get png;

  /// No description provided for @pointYourCameraAtTheQRCodeOnTheOtherDevice.
  ///
  /// In en, this message translates to:
  /// **'Point your camera at the QR code on the other device'**
  String get pointYourCameraAtTheQRCodeOnTheOtherDevice;

  /// No description provided for @points.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get points;

  /// No description provided for @pointsEarned.
  ///
  /// In en, this message translates to:
  /// **'Points Earned'**
  String get pointsEarned;

  /// No description provided for @premiumActive.
  ///
  /// In en, this message translates to:
  /// **'Premium active'**
  String get premiumActive;

  /// No description provided for @previousCard.
  ///
  /// In en, this message translates to:
  /// **'Previous card'**
  String get previousCard;

  /// No description provided for @priceRs.
  ///
  /// In en, this message translates to:
  /// **'Price (Rs)'**
  String get priceRs;

  /// No description provided for @pro.
  ///
  /// In en, this message translates to:
  /// **'PRO'**
  String get pro;

  /// No description provided for @proTemplate.
  ///
  /// In en, this message translates to:
  /// **'PRO template'**
  String get proTemplate;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @profileCheck.
  ///
  /// In en, this message translates to:
  /// **'Profile Check'**
  String get profileCheck;

  /// No description provided for @profileStrength.
  ///
  /// In en, this message translates to:
  /// **'Profile Strength'**
  String get profileStrength;

  /// No description provided for @profileViewers.
  ///
  /// In en, this message translates to:
  /// **'Profile Viewers'**
  String get profileViewers;

  /// No description provided for @profileViews.
  ///
  /// In en, this message translates to:
  /// **'Profile Views'**
  String get profileViews;

  /// No description provided for @programDetails.
  ///
  /// In en, this message translates to:
  /// **'Program Details'**
  String get programDetails;

  /// No description provided for @programName.
  ///
  /// In en, this message translates to:
  /// **'Program Name'**
  String get programName;

  /// No description provided for @programNotFound.
  ///
  /// In en, this message translates to:
  /// **'Program not found'**
  String get programNotFound;

  /// No description provided for @programType.
  ///
  /// In en, this message translates to:
  /// **'Program Type'**
  String get programType;

  /// No description provided for @qrCode.
  ///
  /// In en, this message translates to:
  /// **'QR Code'**
  String get qrCode;

  /// No description provided for @qrScans.
  ///
  /// In en, this message translates to:
  /// **'QR Scans'**
  String get qrScans;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @readAll.
  ///
  /// In en, this message translates to:
  /// **'Read All'**
  String get readAll;

  /// No description provided for @readOnly2.
  ///
  /// In en, this message translates to:
  /// **'Read only'**
  String get readOnly2;

  /// No description provided for @received1Stamp.
  ///
  /// In en, this message translates to:
  /// **'Received 1 Stamp'**
  String get received1Stamp;

  /// No description provided for @recentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get recentActivity;

  /// No description provided for @redeemAnotherReward.
  ///
  /// In en, this message translates to:
  /// **'Redeem Another Reward'**
  String get redeemAnotherReward;

  /// No description provided for @redeemReward.
  ///
  /// In en, this message translates to:
  /// **'Redeem Reward'**
  String get redeemReward;

  /// No description provided for @redeemedFreeCoffee.
  ///
  /// In en, this message translates to:
  /// **'Redeemed Free Coffee'**
  String get redeemedFreeCoffee;

  /// No description provided for @refreshQR.
  ///
  /// In en, this message translates to:
  /// **'Refresh QR'**
  String get refreshQR;

  /// No description provided for @region.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get region;

  /// No description provided for @rembiro.
  ///
  /// In en, this message translates to:
  /// **'Rembiro'**
  String get rembiro;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @removeEmployee.
  ///
  /// In en, this message translates to:
  /// **'Remove Employee'**
  String get removeEmployee;

  /// No description provided for @renewPlan.
  ///
  /// In en, this message translates to:
  /// **'Renew Plan'**
  String get renewPlan;

  /// No description provided for @requestPending.
  ///
  /// In en, this message translates to:
  /// **'Request pending'**
  String get requestPending;

  /// No description provided for @requestPending2.
  ///
  /// In en, this message translates to:
  /// **'Request Pending'**
  String get requestPending2;

  /// No description provided for @requestRejected.
  ///
  /// In en, this message translates to:
  /// **'Request rejected'**
  String get requestRejected;

  /// No description provided for @requestSubscription.
  ///
  /// In en, this message translates to:
  /// **'Request subscription'**
  String get requestSubscription;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @rewardCompletedShowThisCardToRedeem.
  ///
  /// In en, this message translates to:
  /// **'Reward Completed! Show this card to redeem.'**
  String get rewardCompletedShowThisCardToRedeem;

  /// No description provided for @rewardCompleted.
  ///
  /// In en, this message translates to:
  /// **'Reward Completed! 🎉'**
  String get rewardCompleted;

  /// No description provided for @rewardDetails.
  ///
  /// In en, this message translates to:
  /// **'Reward Details'**
  String get rewardDetails;

  /// No description provided for @rewardProgram.
  ///
  /// In en, this message translates to:
  /// **'Reward Program'**
  String get rewardProgram;

  /// No description provided for @rewardPrograms.
  ///
  /// In en, this message translates to:
  /// **'Reward Programs'**
  String get rewardPrograms;

  /// No description provided for @rewardRedeemed.
  ///
  /// In en, this message translates to:
  /// **'Reward Redeemed!'**
  String get rewardRedeemed;

  /// No description provided for @rewards.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get rewards;

  /// No description provided for @rewardsEarned.
  ///
  /// In en, this message translates to:
  /// **'Rewards Earned'**
  String get rewardsEarned;

  /// No description provided for @rs1600BilledMonthly.
  ///
  /// In en, this message translates to:
  /// **'Rs 1,600 billed monthly'**
  String get rs1600BilledMonthly;

  /// No description provided for @rs8300BilledYearly.
  ///
  /// In en, this message translates to:
  /// **'Rs 8,300 billed yearly'**
  String get rs8300BilledYearly;

  /// No description provided for @saimyousufYGmailCom.
  ///
  /// In en, this message translates to:
  /// **'saimyousuf.y@gmail.com'**
  String get saimyousufYGmailCom;

  /// No description provided for @save2.
  ///
  /// In en, this message translates to:
  /// **'SAVE'**
  String get save2;

  /// No description provided for @saveYourWorkIDCardToPhoneOrWallet.
  ///
  /// In en, this message translates to:
  /// **'Save your work ID card to phone or wallet'**
  String get saveYourWorkIDCardToPhoneOrWallet;

  /// No description provided for @scan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scan;

  /// No description provided for @scanAUserQRCodeToAddThemAsEmployee.
  ///
  /// In en, this message translates to:
  /// **'Scan a user QR code to add them as employee'**
  String get scanAUserQRCodeToAddThemAsEmployee;

  /// No description provided for @scanAnyUserOrBusinessQRToAddEmployee.
  ///
  /// In en, this message translates to:
  /// **'Scan any user or business QR to add employee'**
  String get scanAnyUserOrBusinessQRToAddEmployee;

  /// No description provided for @scanBusinessQRToRedeem.
  ///
  /// In en, this message translates to:
  /// **'Scan Business QR to Redeem'**
  String get scanBusinessQRToRedeem;

  /// No description provided for @scanCustomerQRCode.
  ///
  /// In en, this message translates to:
  /// **'Scan Customer QR Code'**
  String get scanCustomerQRCode;

  /// No description provided for @scanEmployeeProfile.
  ///
  /// In en, this message translates to:
  /// **'Scan employee profile'**
  String get scanEmployeeProfile;

  /// No description provided for @scanQR.
  ///
  /// In en, this message translates to:
  /// **'Scan QR'**
  String get scanQR;

  /// No description provided for @scanQRShowQR.
  ///
  /// In en, this message translates to:
  /// **'Scan QR / show QR'**
  String get scanQRShowQR;

  /// No description provided for @scanQRCode.
  ///
  /// In en, this message translates to:
  /// **'Scan QR Code'**
  String get scanQRCode;

  /// No description provided for @scanQRShownOnTheOtherDevice.
  ///
  /// In en, this message translates to:
  /// **'Scan QR shown on the other device'**
  String get scanQRShownOnTheOtherDevice;

  /// No description provided for @scanToInvite.
  ///
  /// In en, this message translates to:
  /// **'Scan to Invite'**
  String get scanToInvite;

  /// No description provided for @searchByUsername.
  ///
  /// In en, this message translates to:
  /// **'Search by username...'**
  String get searchByUsername;

  /// No description provided for @searchLinks.
  ///
  /// In en, this message translates to:
  /// **'Search links'**
  String get searchLinks;

  /// No description provided for @searchNameEmailOrCompany.
  ///
  /// In en, this message translates to:
  /// **'Search name, email or company'**
  String get searchNameEmailOrCompany;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get seeAll;

  /// No description provided for @seeAllActivityIsMockedNewActivitiesWillAppearAsLeadsAreAdded.
  ///
  /// In en, this message translates to:
  /// **'See all activity is mocked. New activities will appear as leads are added.'**
  String get seeAllActivityIsMockedNewActivitiesWillAppearAsLeadsAreAdded;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// No description provided for @selectMarkers.
  ///
  /// In en, this message translates to:
  /// **'Select Markers'**
  String get selectMarkers;

  /// No description provided for @selectRegion.
  ///
  /// In en, this message translates to:
  /// **'Select Region'**
  String get selectRegion;

  /// No description provided for @setTextUnderTheLinkIcon.
  ///
  /// In en, this message translates to:
  /// **'Set text under the link icon'**
  String get setTextUnderTheLinkIcon;

  /// No description provided for @setYourOwnColorsPhotosAndBackground.
  ///
  /// In en, this message translates to:
  /// **'Set your own colors, photos and background.'**
  String get setYourOwnColorsPhotosAndBackground;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @shareCard.
  ///
  /// In en, this message translates to:
  /// **'Share card'**
  String get shareCard;

  /// No description provided for @shareDifferentLinksOnEachCard.
  ///
  /// In en, this message translates to:
  /// **'Share different links on each card'**
  String get shareDifferentLinksOnEachCard;

  /// No description provided for @shareProfile.
  ///
  /// In en, this message translates to:
  /// **'Share Profile'**
  String get shareProfile;

  /// No description provided for @showLink.
  ///
  /// In en, this message translates to:
  /// **'Show link'**
  String get showLink;

  /// No description provided for @showOnThisCard.
  ///
  /// In en, this message translates to:
  /// **'Show on this card'**
  String get showOnThisCard;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInWithGoogle;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @skipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get skipForNow;

  /// No description provided for @slotMin.
  ///
  /// In en, this message translates to:
  /// **'Slot (min)'**
  String get slotMin;

  /// No description provided for @softwareEngineer.
  ///
  /// In en, this message translates to:
  /// **'Software Engineer'**
  String get softwareEngineer;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @sortOptions.
  ///
  /// In en, this message translates to:
  /// **'Sort Options'**
  String get sortOptions;

  /// No description provided for @specialInstructions.
  ///
  /// In en, this message translates to:
  /// **'Special instructions'**
  String get specialInstructions;

  /// No description provided for @stampCard.
  ///
  /// In en, this message translates to:
  /// **'Stamp Card'**
  String get stampCard;

  /// No description provided for @stampIcon.
  ///
  /// In en, this message translates to:
  /// **'Stamp Icon'**
  String get stampIcon;

  /// No description provided for @stamps.
  ///
  /// In en, this message translates to:
  /// **'Stamps'**
  String get stamps;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'START'**
  String get start;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDate;

  /// No description provided for @startHour.
  ///
  /// In en, this message translates to:
  /// **'Start hour'**
  String get startHour;

  /// No description provided for @startNetworkingSmarterWithBarqody.
  ///
  /// In en, this message translates to:
  /// **'Start networking smarter with Barqody.'**
  String get startNetworkingSmarterWithBarqody;

  /// No description provided for @stats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get stats;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @subscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get subscription;

  /// No description provided for @subscriptionRequestSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Subscription request submitted'**
  String get subscriptionRequestSubmitted;

  /// No description provided for @subscriptionRequestSubmitted2.
  ///
  /// In en, this message translates to:
  /// **'Subscription request submitted.'**
  String get subscriptionRequestSubmitted2;

  /// No description provided for @swipeToBrowseCards.
  ///
  /// In en, this message translates to:
  /// **'Swipe to browse cards'**
  String get swipeToBrowseCards;

  /// No description provided for @takeAQuickSelfieForAttendanceVerification.
  ///
  /// In en, this message translates to:
  /// **'Take a quick selfie for attendance verification'**
  String get takeAQuickSelfieForAttendanceVerification;

  /// No description provided for @tapSocialLinksAboveToAddAndActivateProfiles.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Social Links\" above to add and activate profiles.'**
  String get tapSocialLinksAboveToAddAndActivateProfiles;

  /// No description provided for @tapOnTheMapOrUseYourCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Tap on the map or use your current location'**
  String get tapOnTheMapOrUseYourCurrentLocation;

  /// No description provided for @tapToAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Tap to add photo'**
  String get tapToAddPhoto;

  /// No description provided for @tapToShareQRCode.
  ///
  /// In en, this message translates to:
  /// **'Tap to share QR code'**
  String get tapToShareQRCode;

  /// No description provided for @tapni.
  ///
  /// In en, this message translates to:
  /// **'tapni'**
  String get tapni;

  /// No description provided for @teamAttendance.
  ///
  /// In en, this message translates to:
  /// **'Team Attendance'**
  String get teamAttendance;

  /// No description provided for @template.
  ///
  /// In en, this message translates to:
  /// **'Template'**
  String get template;

  /// No description provided for @templates.
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get templates;

  /// No description provided for @thankYouFeedbackSubmissionsAreMockOnly.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Feedback submissions are mock only.'**
  String get thankYouFeedbackSubmissionsAreMockOnly;

  /// No description provided for @thisCardAndItsQRCodeWillBeRemoved.
  ///
  /// In en, this message translates to:
  /// **'This card and its QR code will be removed.'**
  String get thisCardAndItsQRCodeWillBeRemoved;

  /// No description provided for @thisFeatureIsExclusivelyAvailableToBusinessUsers.
  ///
  /// In en, this message translates to:
  /// **'This feature is exclusively available to Business users.'**
  String get thisFeatureIsExclusivelyAvailableToBusinessUsers;

  /// No description provided for @thisIsAlreadyYourUsername.
  ///
  /// In en, this message translates to:
  /// **'This is already your username.'**
  String get thisIsAlreadyYourUsername;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @thisWillPermanentlyDeleteThisRewardProgramAndAllItsEnrollments.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete this reward program and all its enrollments.'**
  String get thisWillPermanentlyDeleteThisRewardProgramAndAllItsEnrollments;

  /// No description provided for @todayIsYourWeekend.
  ///
  /// In en, this message translates to:
  /// **'Today is your weekend'**
  String get todayIsYourWeekend;

  /// No description provided for @today315PM.
  ///
  /// In en, this message translates to:
  /// **'Today • 3:15 PM'**
  String get today315PM;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @trackYourOrders.
  ///
  /// In en, this message translates to:
  /// **'Track your orders'**
  String get trackYourOrders;

  /// No description provided for @transactionReferenceOptional.
  ///
  /// In en, this message translates to:
  /// **'Transaction reference (optional)'**
  String get transactionReferenceOptional;

  /// No description provided for @transactionReferenceNumberOptional.
  ///
  /// In en, this message translates to:
  /// **'Transaction reference number (optional)'**
  String get transactionReferenceNumberOptional;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @tryBusinessPro.
  ///
  /// In en, this message translates to:
  /// **'Try Business Pro'**
  String get tryBusinessPro;

  /// No description provided for @tryBusinessPro2.
  ///
  /// In en, this message translates to:
  /// **'Try Business Pro.'**
  String get tryBusinessPro2;

  /// No description provided for @businessProBrand.
  ///
  /// In en, this message translates to:
  /// **'Business Pro'**
  String get businessProBrand;

  /// No description provided for @upgradeYourBusiness.
  ///
  /// In en, this message translates to:
  /// **'Upgrade your business'**
  String get upgradeYourBusiness;

  /// No description provided for @businessProIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Do more with BarQody for Business, build trust with a verified badge, and access other premium benefits all in one subscription.'**
  String get businessProIntroBody;

  /// No description provided for @byContinuingYouAgreeTo.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you agree to our'**
  String get byContinuingYouAgreeTo;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @andConjunction.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get andConjunction;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @typeAtLeast2CharactersOfAUsernameToSearch.
  ///
  /// In en, this message translates to:
  /// **'Type at least 2 characters of a username to search.'**
  String get typeAtLeast2CharactersOfAUsernameToSearch;

  /// No description provided for @typeThe8CharacterCodeShownUnderTheQR.
  ///
  /// In en, this message translates to:
  /// **'Type the 8-character code shown under the QR.'**
  String get typeThe8CharacterCodeShownUnderTheQR;

  /// No description provided for @underDevelopmentLoginViaEmailPasswordInstead.
  ///
  /// In en, this message translates to:
  /// **'Under Development - Login via email/password instead.'**
  String get underDevelopmentLoginViaEmailPasswordInstead;

  /// No description provided for @unstampIcon.
  ///
  /// In en, this message translates to:
  /// **'Unstamp Icon'**
  String get unstampIcon;

  /// No description provided for @upgradeNow.
  ///
  /// In en, this message translates to:
  /// **'Upgrade now'**
  String get upgradeNow;

  /// No description provided for @upgradeTo.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to'**
  String get upgradeTo;

  /// No description provided for @upgradeToTapniPRO.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Tapni PRO'**
  String get upgradeToTapniPRO;

  /// No description provided for @useATemplate.
  ///
  /// In en, this message translates to:
  /// **'Use a template'**
  String get useATemplate;

  /// No description provided for @useBarqodyOnOtherPhonesOrTabletsYouStayInControlLogOutAnyDeviceAnytime.
  ///
  /// In en, this message translates to:
  /// **'Use Barqody on other phones or tablets. You stay in control — log out any device anytime.'**
  String
  get useBarqodyOnOtherPhonesOrTabletsYouStayInControlLogOutAnyDeviceAnytime;

  /// No description provided for @useBarqodyOnYourPhoneToScanThisCode.
  ///
  /// In en, this message translates to:
  /// **'Use Barqody on your phone to scan this code'**
  String get useBarqodyOnYourPhoneToScanThisCode;

  /// No description provided for @useDefaultIcon.
  ///
  /// In en, this message translates to:
  /// **'Use default icon'**
  String get useDefaultIcon;

  /// No description provided for @useThisPhoto.
  ///
  /// In en, this message translates to:
  /// **'Use This Photo'**
  String get useThisPhoto;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'USER'**
  String get user;

  /// No description provided for @version101.
  ///
  /// In en, this message translates to:
  /// **'Version: 1.0.1'**
  String get version101;

  /// No description provided for @viewAndUpdateOrdersFromYourCustomers.
  ///
  /// In en, this message translates to:
  /// **'View and update orders from your customers'**
  String get viewAndUpdateOrdersFromYourCustomers;

  /// No description provided for @viewProfile.
  ///
  /// In en, this message translates to:
  /// **'View Profile'**
  String get viewProfile;

  /// No description provided for @views.
  ///
  /// In en, this message translates to:
  /// **'Views'**
  String get views;

  /// No description provided for @website.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get website;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcomeBack;

  /// No description provided for @welcomeToAccountCenter.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Account Center'**
  String get welcomeToAccountCenter;

  /// No description provided for @whenABusinessAddsYouAsEmployeeYourEmployeeCardWillAppearHereYouCanCustomizeItsDe.
  ///
  /// In en, this message translates to:
  /// **'When a business adds you as employee, your employee card will appear here. You can customize its design anytime.'**
  String
  get whenABusinessAddsYouAsEmployeeYourEmployeeCardWillAppearHereYouCanCustomizeItsDe;

  /// No description provided for @whenABusinessEnrollsYouInTheirRewardProgramItWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'When a business enrolls you in their reward program, it will appear here.'**
  String get whenABusinessEnrollsYouInTheirRewardProgramItWillAppearHere;

  /// No description provided for @whenABusinessInvitesYouToTheirTeamItWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'When a business invites you to their team, it will appear here.'**
  String get whenABusinessInvitesYouToTheirTeamItWillAppearHere;

  /// No description provided for @whenTurnedOffThisLinkWontBeShownOnYourProfile.
  ///
  /// In en, this message translates to:
  /// **'When turned off this link won\'t be shown on your profile'**
  String get whenTurnedOffThisLinkWontBeShownOnYourProfile;

  /// No description provided for @writeSomethingAboutYouOrYourBrand.
  ///
  /// In en, this message translates to:
  /// **'Write something about you or your brand'**
  String get writeSomethingAboutYouOrYourBrand;

  /// No description provided for @yearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get yearly;

  /// No description provided for @yesterday542PM.
  ///
  /// In en, this message translates to:
  /// **'Yesterday • 5:42 PM'**
  String get yesterday542PM;

  /// No description provided for @yourCategories.
  ///
  /// In en, this message translates to:
  /// **'Your categories'**
  String get yourCategories;

  /// No description provided for @yourEmployeeCardsFromEmployers.
  ///
  /// In en, this message translates to:
  /// **'Your employee cards from employers'**
  String get yourEmployeeCardsFromEmployers;

  /// No description provided for @yourFreeCoffeeHasBeenSuccessfullyRedeemed.
  ///
  /// In en, this message translates to:
  /// **'Your Free Coffee has been successfully redeemed.'**
  String get yourFreeCoffeeHasBeenSuccessfullyRedeemed;

  /// No description provided for @yourRewards.
  ///
  /// In en, this message translates to:
  /// **'Your Rewards'**
  String get yourRewards;

  /// No description provided for @yourSubscriptionHasEndedTapTheInfoIconForDetails.
  ///
  /// In en, this message translates to:
  /// **'Your subscription has ended. Tap the info icon for details.'**
  String get yourSubscriptionHasEndedTapTheInfoIconForDetails;

  /// No description provided for @yourname.
  ///
  /// In en, this message translates to:
  /// **'yourname'**
  String get yourname;

  /// No description provided for @n10Discount.
  ///
  /// In en, this message translates to:
  /// **'10% Discount'**
  String get n10Discount;

  /// No description provided for @avatarTAPPED.
  ///
  /// In en, this message translates to:
  /// **'AVATAR TAPPED'**
  String get avatarTAPPED;

  /// No description provided for @accountHolderName.
  ///
  /// In en, this message translates to:
  /// **'Account holder name'**
  String get accountHolderName;

  /// No description provided for @accountNumber.
  ///
  /// In en, this message translates to:
  /// **'Account number'**
  String get accountNumber;

  /// No description provided for @activeNow.
  ///
  /// In en, this message translates to:
  /// **'Active now'**
  String get activeNow;

  /// No description provided for @addBio.
  ///
  /// In en, this message translates to:
  /// **'Add Bio'**
  String get addBio;

  /// No description provided for @addCoverPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add Cover Photo'**
  String get addCoverPhoto;

  /// No description provided for @addFacePhoto.
  ///
  /// In en, this message translates to:
  /// **'Add Face Photo'**
  String get addFacePhoto;

  /// No description provided for @addIntroVoiceNote.
  ///
  /// In en, this message translates to:
  /// **'Add Intro Voice Note'**
  String get addIntroVoiceNote;

  /// No description provided for @addProfileName.
  ///
  /// In en, this message translates to:
  /// **'Add Profile Name'**
  String get addProfileName;

  /// No description provided for @addProfilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Add Profile Photo'**
  String get addProfilePhoto;

  /// No description provided for @addSocialLinks3.
  ///
  /// In en, this message translates to:
  /// **'Add Social Links (3+)'**
  String get addSocialLinks3;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addItem;

  /// No description provided for @addLink2.
  ///
  /// In en, this message translates to:
  /// **'Add link'**
  String get addLink2;

  /// No description provided for @addLinksToYourProfileBelow2.
  ///
  /// In en, this message translates to:
  /// **'Add links to your profile below '**
  String get addLinksToYourProfileBelow2;

  /// No description provided for @holdAndDragToReorderLinks.
  ///
  /// In en, this message translates to:
  /// **'Hold and drag to reorder'**
  String get holdAndDragToReorderLinks;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// No description provided for @addToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get addToCart;

  /// No description provided for @addressOptional.
  ///
  /// In en, this message translates to:
  /// **'Address (optional)'**
  String get addressOptional;

  /// No description provided for @allContactTypes.
  ///
  /// In en, this message translates to:
  /// **'All contact types'**
  String get allContactTypes;

  /// No description provided for @allowedRadiusMeters.
  ///
  /// In en, this message translates to:
  /// **'Allowed radius (meters)'**
  String get allowedRadiusMeters;

  /// No description provided for @almostThere.
  ///
  /// In en, this message translates to:
  /// **'Almost there!'**
  String get almostThere;

  /// No description provided for @alreadyEmployee.
  ///
  /// In en, this message translates to:
  /// **'Already Employee'**
  String get alreadyEmployee;

  /// No description provided for @alreadyHaveAnAccount2.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get alreadyHaveAnAccount2;

  /// No description provided for @alwaysUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Always Up To Date'**
  String get alwaysUpToDate;

  /// No description provided for @areYouSureYouWantToLogOutOfBarqody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out of Barqody?'**
  String get areYouSureYouWantToLogOutOfBarqody;

  /// No description provided for @attendanceFailed.
  ///
  /// In en, this message translates to:
  /// **'Attendance failed'**
  String get attendanceFailed;

  /// No description provided for @backgroundColor2.
  ///
  /// In en, this message translates to:
  /// **'Background Color'**
  String get backgroundColor2;

  /// No description provided for @bookingFailed.
  ///
  /// In en, this message translates to:
  /// **'Booking failed'**
  String get bookingFailed;

  /// No description provided for @brieflyDescribeThisReward.
  ///
  /// In en, this message translates to:
  /// **'Briefly describe this reward...'**
  String get brieflyDescribeThisReward;

  /// No description provided for @businessVerified.
  ///
  /// In en, this message translates to:
  /// **'Business Verified'**
  String get businessVerified;

  /// No description provided for @businessEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Business email address'**
  String get businessEmailAddress;

  /// No description provided for @businessFax.
  ///
  /// In en, this message translates to:
  /// **'Business fax'**
  String get businessFax;

  /// No description provided for @businessPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Business phone number'**
  String get businessPhoneNumber;

  /// No description provided for @businessWebsite.
  ///
  /// In en, this message translates to:
  /// **'Business website'**
  String get businessWebsite;

  /// No description provided for @cameraError.
  ///
  /// In en, this message translates to:
  /// **'Camera error'**
  String get cameraError;

  /// No description provided for @captureFace.
  ///
  /// In en, this message translates to:
  /// **'Capture Face'**
  String get captureFace;

  /// No description provided for @cardCompleted.
  ///
  /// In en, this message translates to:
  /// **'Card Completed'**
  String get cardCompleted;

  /// No description provided for @cardLabel.
  ///
  /// In en, this message translates to:
  /// **'Card Label'**
  String get cardLabel;

  /// No description provided for @cardLabelName.
  ///
  /// In en, this message translates to:
  /// **'Card Label Name'**
  String get cardLabelName;

  /// No description provided for @cardPreview.
  ///
  /// In en, this message translates to:
  /// **'Card Preview'**
  String get cardPreview;

  /// No description provided for @cardTheme.
  ///
  /// In en, this message translates to:
  /// **'Card Theme'**
  String get cardTheme;

  /// No description provided for @cardCreated.
  ///
  /// In en, this message translates to:
  /// **'Card created'**
  String get cardCreated;

  /// No description provided for @cardName.
  ///
  /// In en, this message translates to:
  /// **'Card name'**
  String get cardName;

  /// No description provided for @cardSavedAsJPG.
  ///
  /// In en, this message translates to:
  /// **'Card saved as JPG'**
  String get cardSavedAsJPG;

  /// No description provided for @cardSavedAsPNG.
  ///
  /// In en, this message translates to:
  /// **'Card saved as PNG'**
  String get cardSavedAsPNG;

  /// No description provided for @cardUpdated.
  ///
  /// In en, this message translates to:
  /// **'Card updated'**
  String get cardUpdated;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @checkInFace.
  ///
  /// In en, this message translates to:
  /// **'Check-in Face'**
  String get checkInFace;

  /// No description provided for @checkInSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Check-in successful'**
  String get checkInSuccessful;

  /// No description provided for @checkOutFace.
  ///
  /// In en, this message translates to:
  /// **'Check-out Face'**
  String get checkOutFace;

  /// No description provided for @checkOutSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Check-out successful'**
  String get checkOutSuccessful;

  /// No description provided for @chooseTemplate2.
  ///
  /// In en, this message translates to:
  /// **'Choose template'**
  String get chooseTemplate2;

  /// No description provided for @contactCardBusinessAddress.
  ///
  /// In en, this message translates to:
  /// **'Contact card business address'**
  String get contactCardBusinessAddress;

  /// No description provided for @contactCardCompanyName.
  ///
  /// In en, this message translates to:
  /// **'Contact card company name'**
  String get contactCardCompanyName;

  /// No description provided for @contactCardEmail.
  ///
  /// In en, this message translates to:
  /// **'Contact card email'**
  String get contactCardEmail;

  /// No description provided for @contactCardHomeAddress.
  ///
  /// In en, this message translates to:
  /// **'Contact card home address'**
  String get contactCardHomeAddress;

  /// No description provided for @contactCardPhone.
  ///
  /// In en, this message translates to:
  /// **'Contact card phone'**
  String get contactCardPhone;

  /// No description provided for @contactCardWebsite.
  ///
  /// In en, this message translates to:
  /// **'Contact card website'**
  String get contactCardWebsite;

  /// No description provided for @couldNotCompleteLogin.
  ///
  /// In en, this message translates to:
  /// **'Could not complete login'**
  String get couldNotCompleteLogin;

  /// No description provided for @couldNotCreateQRCode.
  ///
  /// In en, this message translates to:
  /// **'Could not create QR code'**
  String get couldNotCreateQRCode;

  /// No description provided for @couldNotLinkDevice.
  ///
  /// In en, this message translates to:
  /// **'Could not link device'**
  String get couldNotLinkDevice;

  /// No description provided for @couldNotLogOutDevice.
  ///
  /// In en, this message translates to:
  /// **'Could not log out device'**
  String get couldNotLogOutDevice;

  /// No description provided for @couldNotOpenGoogleWallet.
  ///
  /// In en, this message translates to:
  /// **'Could not open Google Wallet'**
  String get couldNotOpenGoogleWallet;

  /// No description provided for @couldNotOpenAppleWallet.
  ///
  /// In en, this message translates to:
  /// **'Could not open Apple Wallet'**
  String get couldNotOpenAppleWallet;

  /// No description provided for @couldNotSaveCardDesign.
  ///
  /// In en, this message translates to:
  /// **'Could not save card design'**
  String get couldNotSaveCardDesign;

  /// No description provided for @couldNotUpdateProfileVisibility.
  ///
  /// In en, this message translates to:
  /// **'Could not update profile visibility'**
  String get couldNotUpdateProfileVisibility;

  /// No description provided for @createGallery.
  ///
  /// In en, this message translates to:
  /// **'Create Gallery'**
  String get createGallery;

  /// No description provided for @createACardToShareYourProfile.
  ///
  /// In en, this message translates to:
  /// **'Create a card to share your profile'**
  String get createACardToShareYourProfile;

  /// No description provided for @createCard.
  ///
  /// In en, this message translates to:
  /// **'Create card'**
  String get createCard;

  /// No description provided for @customBank.
  ///
  /// In en, this message translates to:
  /// **'Custom bank'**
  String get customBank;

  /// No description provided for @customersCanBeEnrolledAndStamped.
  ///
  /// In en, this message translates to:
  /// **'Customers can be enrolled and stamped'**
  String get customersCanBeEnrolledAndStamped;

  /// No description provided for @customizeCard.
  ///
  /// In en, this message translates to:
  /// **'Customize card'**
  String get customizeCard;

  /// No description provided for @describeYourLoyaltyProgram.
  ///
  /// In en, this message translates to:
  /// **'Describe your loyalty program'**
  String get describeYourLoyaltyProgram;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get displayName;

  /// No description provided for @dontHaveAnAccount2.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get dontHaveAnAccount2;

  /// No description provided for @eeeDMMMYyyy.
  ///
  /// In en, this message translates to:
  /// **'EEE, d MMM yyyy'**
  String get eeeDMMMYyyy;

  /// No description provided for @editReward.
  ///
  /// In en, this message translates to:
  /// **'Edit Reward'**
  String get editReward;

  /// No description provided for @editItem.
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get editItem;

  /// No description provided for @emailAddress2.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailAddress2;

  /// No description provided for @emailIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get emailIsRequired;

  /// No description provided for @employeeCards.
  ///
  /// In en, this message translates to:
  /// **'Employee Cards'**
  String get employeeCards;

  /// No description provided for @employeeRemoved.
  ///
  /// In en, this message translates to:
  /// **'Employee removed'**
  String get employeeRemoved;

  /// No description provided for @employeeSettingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Employee settings saved'**
  String get employeeSettingsSaved;

  /// No description provided for @enrolledBusinesses.
  ///
  /// In en, this message translates to:
  /// **'Enrolled Businesses'**
  String get enrolledBusinesses;

  /// No description provided for @enterAValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get enterAValidEmail;

  /// No description provided for @enterBioForTheContactCard.
  ///
  /// In en, this message translates to:
  /// **'Enter bio for the contact card'**
  String get enterBioForTheContactCard;

  /// No description provided for @enterProgramName.
  ///
  /// In en, this message translates to:
  /// **'Enter program name'**
  String get enterProgramName;

  /// No description provided for @enterYourBio.
  ///
  /// In en, this message translates to:
  /// **'Enter your bio'**
  String get enterYourBio;

  /// No description provided for @enterYourPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number'**
  String get enterYourPhoneNumber;

  /// No description provided for @enterYourWebsiteURL.
  ///
  /// In en, this message translates to:
  /// **'Enter your website URL'**
  String get enterYourWebsiteURL;

  /// No description provided for @eventBadge2.
  ///
  /// In en, this message translates to:
  /// **'Event badge'**
  String get eventBadge2;

  /// No description provided for @example10StampsFreeCoffee.
  ///
  /// In en, this message translates to:
  /// **'Example: 10 Stamps = Free Coffee'**
  String get example10StampsFreeCoffee;

  /// No description provided for @facePhotoAdded.
  ///
  /// In en, this message translates to:
  /// **'Face Photo Added'**
  String get facePhotoAdded;

  /// No description provided for @failedToAddProgram.
  ///
  /// In en, this message translates to:
  /// **'Failed to add program'**
  String get failedToAddProgram;

  /// No description provided for @failedToAddStamp.
  ///
  /// In en, this message translates to:
  /// **'Failed to add stamp'**
  String get failedToAddStamp;

  /// No description provided for @failedToEnrollCustomer.
  ///
  /// In en, this message translates to:
  /// **'Failed to enroll customer'**
  String get failedToEnrollCustomer;

  /// No description provided for @failedToExchangeContact.
  ///
  /// In en, this message translates to:
  /// **'Failed to exchange contact'**
  String get failedToExchangeContact;

  /// No description provided for @failedToLoadPrograms.
  ///
  /// In en, this message translates to:
  /// **'Failed to load programs'**
  String get failedToLoadPrograms;

  /// No description provided for @failedToPlaceOrder.
  ///
  /// In en, this message translates to:
  /// **'Failed to place order'**
  String get failedToPlaceOrder;

  /// No description provided for @failedToRemove.
  ///
  /// In en, this message translates to:
  /// **'Failed to remove'**
  String get failedToRemove;

  /// No description provided for @failedToSave.
  ///
  /// In en, this message translates to:
  /// **'Failed to save'**
  String get failedToSave;

  /// No description provided for @failedToSaveJPG.
  ///
  /// In en, this message translates to:
  /// **'Failed to save JPG'**
  String get failedToSaveJPG;

  /// No description provided for @failedToSavePNG.
  ///
  /// In en, this message translates to:
  /// **'Failed to save PNG'**
  String get failedToSavePNG;

  /// No description provided for @failedToSaveQRCode.
  ///
  /// In en, this message translates to:
  /// **'Failed to save QR Code.'**
  String get failedToSaveQRCode;

  /// No description provided for @failedToSaveBusinessDetails.
  ///
  /// In en, this message translates to:
  /// **'Failed to save business details'**
  String get failedToSaveBusinessDetails;

  /// No description provided for @failedToUpdateStatus.
  ///
  /// In en, this message translates to:
  /// **'Failed to update status'**
  String get failedToUpdateStatus;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get firstName;

  /// No description provided for @foodBeverage.
  ///
  /// In en, this message translates to:
  /// **'Food & Beverage'**
  String get foodBeverage;

  /// No description provided for @freeDessert.
  ///
  /// In en, this message translates to:
  /// **'Free Dessert'**
  String get freeDessert;

  /// No description provided for @galleryPermissionRequiredPleaseEnableItInSettings.
  ///
  /// In en, this message translates to:
  /// **'Gallery permission required. Please enable it in Settings.'**
  String get galleryPermissionRequiredPleaseEnableItInSettings;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @go2.
  ///
  /// In en, this message translates to:
  /// **'Go '**
  String get go2;

  /// No description provided for @goToToolsLinkedDevices.
  ///
  /// In en, this message translates to:
  /// **'Go to Tools → Linked devices'**
  String get goToToolsLinkedDevices;

  /// No description provided for @googleWalletSetupPending.
  ///
  /// In en, this message translates to:
  /// **'Google Wallet setup pending.'**
  String get googleWalletSetupPending;

  /// No description provided for @appleWalletSetupPending.
  ///
  /// In en, this message translates to:
  /// **'Apple Wallet setup pending.'**
  String get appleWalletSetupPending;

  /// No description provided for @googleWalletSetupPendingProfileLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Google Wallet setup pending. Profile link copied.'**
  String get googleWalletSetupPendingProfileLinkCopied;

  /// No description provided for @appleWalletSetupPendingProfileLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Apple Wallet setup pending. Profile link copied.'**
  String get appleWalletSetupPendingProfileLinkCopied;

  /// No description provided for @growYourBusiness.
  ///
  /// In en, this message translates to:
  /// **'Grow your business'**
  String get growYourBusiness;

  /// No description provided for @guestUser.
  ///
  /// In en, this message translates to:
  /// **'Guest User'**
  String get guestUser;

  /// No description provided for @ibanNumber.
  ///
  /// In en, this message translates to:
  /// **'IBAN number'**
  String get ibanNumber;

  /// No description provided for @inOFFICE.
  ///
  /// In en, this message translates to:
  /// **'IN OFFICE'**
  String get inOFFICE;

  /// No description provided for @invitationPending.
  ///
  /// In en, this message translates to:
  /// **'Invitation Pending'**
  String get invitationPending;

  /// No description provided for @invitationDeclined.
  ///
  /// In en, this message translates to:
  /// **'Invitation declined'**
  String get invitationDeclined;

  /// No description provided for @invitationSentEmployeeWillBeAddedAfterTheyAccept.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent. Employee will be added after they accept.'**
  String get invitationSentEmployeeWillBeAddedAfterTheyAccept;

  /// No description provided for @inviteEmployee.
  ///
  /// In en, this message translates to:
  /// **'Invite Employee'**
  String get inviteEmployee;

  /// No description provided for @inviteAsEmployee.
  ///
  /// In en, this message translates to:
  /// **'Invite as Employee'**
  String get inviteAsEmployee;

  /// No description provided for @jobTitle2.
  ///
  /// In en, this message translates to:
  /// **'Job title'**
  String get jobTitle2;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get lastName;

  /// No description provided for @logInWithQR.
  ///
  /// In en, this message translates to:
  /// **'Log in with QR'**
  String get logInWithQR;

  /// No description provided for @logOutOfThisAccountOnlyOtherAccountsWillStayOnThisPhone.
  ///
  /// In en, this message translates to:
  /// **'Log out of this account only? Other accounts will stay on this phone.'**
  String get logOutOfThisAccountOnlyOtherAccountsWillStayOnThisPhone;

  /// No description provided for @loggedInWithGoogleDemoAccountSaimY.
  ///
  /// In en, this message translates to:
  /// **'Logged in with Google (Demo account: Saim Y)'**
  String get loggedInWithGoogleDemoAccountSaimY;

  /// No description provided for @loggingYouIn.
  ///
  /// In en, this message translates to:
  /// **'Logging you in…'**
  String get loggingYouIn;

  /// No description provided for @loginFailedTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Login failed. Try again.'**
  String get loginFailedTryAgain;

  /// No description provided for @mmmDYyyyHMmA.
  ///
  /// In en, this message translates to:
  /// **'MMM d, yyyy - h:mm a'**
  String get mmmDYyyyHMmA;

  /// No description provided for @mmmmYyyy.
  ///
  /// In en, this message translates to:
  /// **'MMMM yyyy'**
  String get mmmmYyyy;

  /// No description provided for @markAttendance.
  ///
  /// In en, this message translates to:
  /// **'Mark Attendance'**
  String get markAttendance;

  /// No description provided for @myName.
  ///
  /// In en, this message translates to:
  /// **'My Name'**
  String get myName;

  /// No description provided for @myTapniProfile.
  ///
  /// In en, this message translates to:
  /// **'My Tapni Profile'**
  String get myTapniProfile;

  /// No description provided for @nameCannotBeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Name cannot be empty'**
  String get nameCannotBeEmpty;

  /// No description provided for @newLabel.
  ///
  /// In en, this message translates to:
  /// **'New '**
  String get newLabel;

  /// No description provided for @noContactsYet.
  ///
  /// In en, this message translates to:
  /// **'Start networking'**
  String get noContactsYet;

  /// No description provided for @contactsEmptyStepAdd.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add someone'**
  String get contactsEmptyStepAdd;

  /// No description provided for @contactsEmptyStepScan.
  ///
  /// In en, this message translates to:
  /// **'Or scan their QR to connect'**
  String get contactsEmptyStepScan;

  /// No description provided for @contactsEmptyTip.
  ///
  /// In en, this message translates to:
  /// **'Use + to add a contact, or scan their QR from the center button.'**
  String get contactsEmptyTip;

  /// No description provided for @noDetailsYet.
  ///
  /// In en, this message translates to:
  /// **'No details yet'**
  String get noDetailsYet;

  /// No description provided for @noLinksAddedYetNTapAddLinkToGetStarted.
  ///
  /// In en, this message translates to:
  /// **'No links added yet.\nTap \"Add link\" to get started.'**
  String get noLinksAddedYetNTapAddLinkToGetStarted;

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get noMatches;

  /// No description provided for @noReasonProvided.
  ///
  /// In en, this message translates to:
  /// **'No reason provided.'**
  String get noReasonProvided;

  /// No description provided for @notEnrolled.
  ///
  /// In en, this message translates to:
  /// **'Not Enrolled'**
  String get notEnrolled;

  /// No description provided for @numberOfStamps.
  ///
  /// In en, this message translates to:
  /// **'Number of Stamps'**
  String get numberOfStamps;

  /// No description provided for @oneTapToShare.
  ///
  /// In en, this message translates to:
  /// **'One Tap To Share'**
  String get oneTapToShare;

  /// No description provided for @openBarqodyOnYourOtherPhone.
  ///
  /// In en, this message translates to:
  /// **'Open Barqody on your other phone'**
  String get openBarqodyOnYourOtherPhone;

  /// No description provided for @openCamera.
  ///
  /// In en, this message translates to:
  /// **'Open Camera'**
  String get openCamera;

  /// No description provided for @orderInfo.
  ///
  /// In en, this message translates to:
  /// **'Order Info'**
  String get orderInfo;

  /// No description provided for @paperCard2.
  ///
  /// In en, this message translates to:
  /// **'Paper card'**
  String get paperCard2;

  /// No description provided for @passwordMustBeAtLeast4Characters.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 4 characters'**
  String get passwordMustBeAtLeast4Characters;

  /// No description provided for @passwordMustBeAtLeast6Characters.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordMustBeAtLeast6Characters;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @phoneIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone is required'**
  String get phoneIsRequired;

  /// No description provided for @phoneNumber2.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber2;

  /// No description provided for @pickLocation.
  ///
  /// In en, this message translates to:
  /// **'Pick Location'**
  String get pickLocation;

  /// No description provided for @pleaseEnterAPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter a password'**
  String get pleaseEnterAPassword;

  /// No description provided for @pleaseEnterAUsername.
  ///
  /// In en, this message translates to:
  /// **'Please enter a username'**
  String get pleaseEnterAUsername;

  /// No description provided for @pleaseEnterAValidEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get pleaseEnterAValidEmailAddress;

  /// No description provided for @pleaseEnterAValidNumberOfStamps.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid number of stamps'**
  String get pleaseEnterAValidNumberOfStamps;

  /// No description provided for @pleaseEnterYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get pleaseEnterYourEmail;

  /// No description provided for @pleaseEnterYourName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get pleaseEnterYourName;

  /// No description provided for @pleaseEnterYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get pleaseEnterYourPassword;

  /// No description provided for @pointTheCameraAtAQRCodeToScanAutomatically.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a QR code to scan automatically.'**
  String get pointTheCameraAtAQRCodeToScanAutomatically;

  /// No description provided for @pointTheCameraAtAnEventBadgeAndTapTheCameraButton.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at an event badge and tap the Camera button.'**
  String get pointTheCameraAtAnEventBadgeAndTapTheCameraButton;

  /// No description provided for @pointTheCameraAtPaperCardAndTapTheCameraButton.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at paper card and tap the Camera button.'**
  String get pointTheCameraAtPaperCardAndTapTheCameraButton;

  /// No description provided for @preparingQRCode.
  ///
  /// In en, this message translates to:
  /// **'Preparing QR code…'**
  String get preparingQRCode;

  /// No description provided for @profileNotFound.
  ///
  /// In en, this message translates to:
  /// **'Profile not found.'**
  String get profileNotFound;

  /// No description provided for @profileUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully!'**
  String get profileUpdatedSuccessfully;

  /// No description provided for @qrCodeSavedToGallery.
  ///
  /// In en, this message translates to:
  /// **'QR Code saved to gallery!'**
  String get qrCodeSavedToGallery;

  /// No description provided for @qrCodeExpired.
  ///
  /// In en, this message translates to:
  /// **'QR code expired'**
  String get qrCodeExpired;

  /// No description provided for @qrCodeExpiredTapRefresh.
  ///
  /// In en, this message translates to:
  /// **'QR code expired. Tap refresh.'**
  String get qrCodeExpiredTapRefresh;

  /// No description provided for @realEstate.
  ///
  /// In en, this message translates to:
  /// **'Real Estate'**
  String get realEstate;

  /// No description provided for @receiptAttached.
  ///
  /// In en, this message translates to:
  /// **'Receipt attached'**
  String get receiptAttached;

  /// No description provided for @renewYourSubscriptionToRestoreFullAccessToYourPremiumFeaturesAndData.
  ///
  /// In en, this message translates to:
  /// **'Renew your subscription to restore full access to your premium features and data.'**
  String
  get renewYourSubscriptionToRestoreFullAccessToYourPremiumFeaturesAndData;

  /// No description provided for @retakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Retake Photo'**
  String get retakePhoto;

  /// No description provided for @rewardTitle.
  ///
  /// In en, this message translates to:
  /// **'Reward Title'**
  String get rewardTitle;

  /// No description provided for @rewardUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Reward Unlocked 🎉'**
  String get rewardUnlocked;

  /// No description provided for @roleOrCompany.
  ///
  /// In en, this message translates to:
  /// **'Role or company'**
  String get roleOrCompany;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @saveContact.
  ///
  /// In en, this message translates to:
  /// **'Save Contact'**
  String get saveContact;

  /// No description provided for @saveProfile.
  ///
  /// In en, this message translates to:
  /// **'Save Profile'**
  String get saveProfile;

  /// No description provided for @saveSettings.
  ///
  /// In en, this message translates to:
  /// **'Save Settings'**
  String get saveSettings;

  /// No description provided for @saveUsername.
  ///
  /// In en, this message translates to:
  /// **'Save Username'**
  String get saveUsername;

  /// No description provided for @saveCard.
  ///
  /// In en, this message translates to:
  /// **'Save card'**
  String get saveCard;

  /// No description provided for @saveContact2.
  ///
  /// In en, this message translates to:
  /// **'Save contact'**
  String get saveContact2;

  /// No description provided for @savedLocallySyncMayHaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Saved locally. Sync may have failed.'**
  String get savedLocallySyncMayHaveFailed;

  /// No description provided for @scanAQRCodeOrAddSomeoneYouMetToBuildYourNetwork.
  ///
  /// In en, this message translates to:
  /// **'Scan a QR or add people you meet to grow your circle.'**
  String get scanAQRCodeOrAddSomeoneYouMetToBuildYourNetwork;

  /// No description provided for @scannedViaQR.
  ///
  /// In en, this message translates to:
  /// **'Scanned via QR'**
  String get scannedViaQR;

  /// No description provided for @screenTheme.
  ///
  /// In en, this message translates to:
  /// **'Screen Theme'**
  String get screenTheme;

  /// No description provided for @searchFailedTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Search failed. Try again.'**
  String get searchFailedTryAgain;

  /// No description provided for @selectCompany.
  ///
  /// In en, this message translates to:
  /// **'Select Company'**
  String get selectCompany;

  /// No description provided for @selectDateRange.
  ///
  /// In en, this message translates to:
  /// **'Select Date Range'**
  String get selectDateRange;

  /// No description provided for @selectEndDate.
  ///
  /// In en, this message translates to:
  /// **'Select End Date'**
  String get selectEndDate;

  /// No description provided for @selectStartDate.
  ///
  /// In en, this message translates to:
  /// **'Select Start Date'**
  String get selectStartDate;

  /// No description provided for @sendInvitation.
  ///
  /// In en, this message translates to:
  /// **'Send Invitation'**
  String get sendInvitation;

  /// No description provided for @sendInvitationForAttendance.
  ///
  /// In en, this message translates to:
  /// **'Send invitation for attendance'**
  String get sendInvitationForAttendance;

  /// No description provided for @shareLink.
  ///
  /// In en, this message translates to:
  /// **'Share Link'**
  String get shareLink;

  /// No description provided for @shiftTiming.
  ///
  /// In en, this message translates to:
  /// **'Shift Timing'**
  String get shiftTiming;

  /// No description provided for @smartContactCapture.
  ///
  /// In en, this message translates to:
  /// **'Smart Contact Capture'**
  String get smartContactCapture;

  /// No description provided for @stampBorderColor.
  ///
  /// In en, this message translates to:
  /// **'Stamp Border Color'**
  String get stampBorderColor;

  /// No description provided for @stampColor.
  ///
  /// In en, this message translates to:
  /// **'Stamp Color'**
  String get stampColor;

  /// No description provided for @stampIconsOptional.
  ///
  /// In en, this message translates to:
  /// **'Stamp Icons (Optional)'**
  String get stampIconsOptional;

  /// No description provided for @stampsGiven.
  ///
  /// In en, this message translates to:
  /// **'Stamps Given'**
  String get stampsGiven;

  /// No description provided for @startBuildingYourNetwork.
  ///
  /// In en, this message translates to:
  /// **'Start building your network'**
  String get startBuildingYourNetwork;

  /// No description provided for @streetName.
  ///
  /// In en, this message translates to:
  /// **'Street name'**
  String get streetName;

  /// No description provided for @switchToABusinessAccountToUnlockFullAccess.
  ///
  /// In en, this message translates to:
  /// **'Switch to a Business account to unlock full access.'**
  String get switchToABusinessAccountToUnlockFullAccess;

  /// No description provided for @tapLinkADeviceAndScanThisQR.
  ///
  /// In en, this message translates to:
  /// **'Tap Link a device and scan this QR'**
  String get tapLinkADeviceAndScanThisQR;

  /// No description provided for @tapToAddImage.
  ///
  /// In en, this message translates to:
  /// **'Tap to add image'**
  String get tapToAddImage;

  /// No description provided for @tapToChange.
  ///
  /// In en, this message translates to:
  /// **'Tap to change'**
  String get tapToChange;

  /// No description provided for @templateAppliedLocallySyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Template applied locally. Sync failed.'**
  String get templateAppliedLocallySyncFailed;

  /// No description provided for @textColor.
  ///
  /// In en, this message translates to:
  /// **'Text Color'**
  String get textColor;

  /// No description provided for @thisAccount.
  ///
  /// In en, this message translates to:
  /// **'This account'**
  String get thisAccount;

  /// No description provided for @thisFeatureIsExclusivelyAvailableToBusinessUsers2.
  ///
  /// In en, this message translates to:
  /// **'This feature is exclusively available to Business users. '**
  String get thisFeatureIsExclusivelyAvailableToBusinessUsers2;

  /// No description provided for @thisPersonIsOnYourTeam.
  ///
  /// In en, this message translates to:
  /// **'This person is on your team'**
  String get thisPersonIsOnYourTeam;

  /// No description provided for @thisProgramIsPaused.
  ///
  /// In en, this message translates to:
  /// **'This program is paused'**
  String get thisProgramIsPaused;

  /// No description provided for @totalStamps.
  ///
  /// In en, this message translates to:
  /// **'Total Stamps'**
  String get totalStamps;

  /// No description provided for @tryADifferentNameEmailOrCompany.
  ///
  /// In en, this message translates to:
  /// **'Try a different name, email, or company.'**
  String get tryADifferentNameEmailOrCompany;

  /// No description provided for @unableToSaveProfileTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Unable to save profile. Try again.'**
  String get unableToSaveProfileTryAgain;

  /// No description provided for @unableToUpdateUsernameTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Unable to update username. Try again.'**
  String get unableToUpdateUsernameTryAgain;

  /// No description provided for @underDevelopmentLoginViaEmailPasswordInstead2.
  ///
  /// In en, this message translates to:
  /// **'Under Development - Login via email/password instead. '**
  String get underDevelopmentLoginViaEmailPasswordInstead2;

  /// No description provided for @unknownUser.
  ///
  /// In en, this message translates to:
  /// **'Unknown User'**
  String get unknownUser;

  /// No description provided for @updateGPSLocation.
  ///
  /// In en, this message translates to:
  /// **'Update GPS Location'**
  String get updateGPSLocation;

  /// No description provided for @updateStatus.
  ///
  /// In en, this message translates to:
  /// **'Update Status'**
  String get updateStatus;

  /// No description provided for @updateCart.
  ///
  /// In en, this message translates to:
  /// **'Update cart'**
  String get updateCart;

  /// No description provided for @updateItem.
  ///
  /// In en, this message translates to:
  /// **'Update item'**
  String get updateItem;

  /// No description provided for @upgradeTo2.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to '**
  String get upgradeTo2;

  /// No description provided for @upgradeToBusinessPRO.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Business PRO'**
  String get upgradeToBusinessPRO;

  /// No description provided for @uploadReceiptOptional.
  ///
  /// In en, this message translates to:
  /// **'Upload receipt (optional)'**
  String get uploadReceiptOptional;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use My Location'**
  String get useMyLocation;

  /// No description provided for @useLettersNumbersUnderscoresOrHyphensOnly.
  ///
  /// In en, this message translates to:
  /// **'Use letters, numbers, underscores or hyphens only'**
  String get useLettersNumbersUnderscoresOrHyphensOnly;

  /// No description provided for @usernameMustBeAtLeast3Characters.
  ///
  /// In en, this message translates to:
  /// **'Username must be at least 3 characters'**
  String get usernameMustBeAtLeast3Characters;

  /// No description provided for @usernameMustBeAtMost30Characters.
  ///
  /// In en, this message translates to:
  /// **'Username must be at most 30 characters'**
  String get usernameMustBeAtMost30Characters;

  /// No description provided for @usernameUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Username updated successfully!'**
  String get usernameUpdatedSuccessfully;

  /// No description provided for @usernameAvailable.
  ///
  /// In en, this message translates to:
  /// **'This username is available'**
  String get usernameAvailable;

  /// No description provided for @usernameUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This username is unavailable'**
  String get usernameUnavailable;

  /// No description provided for @usernameAlreadyTaken.
  ///
  /// In en, this message translates to:
  /// **'This username is already taken'**
  String get usernameAlreadyTaken;

  /// No description provided for @checkingUsername.
  ///
  /// In en, this message translates to:
  /// **'Checking availability…'**
  String get checkingUsername;

  /// No description provided for @claimThisUsername.
  ///
  /// In en, this message translates to:
  /// **'Claim this username'**
  String get claimThisUsername;

  /// No description provided for @claimUsernameTitle.
  ///
  /// In en, this message translates to:
  /// **'Claim username'**
  String get claimUsernameTitle;

  /// No description provided for @claimUsernameSubtitle.
  ///
  /// In en, this message translates to:
  /// **'If you represent a business or brand, submit a claim for review.'**
  String get claimUsernameSubtitle;

  /// No description provided for @claimReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Why should you own this username?'**
  String get claimReasonHint;

  /// No description provided for @claimReasonMinLength.
  ///
  /// In en, this message translates to:
  /// **'Please explain in at least 10 characters'**
  String get claimReasonMinLength;

  /// No description provided for @businessEmailOptional.
  ///
  /// In en, this message translates to:
  /// **'Business email (optional)'**
  String get businessEmailOptional;

  /// No description provided for @submitClaim.
  ///
  /// In en, this message translates to:
  /// **'Submit claim'**
  String get submitClaim;

  /// No description provided for @claimSubmittedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Claim submitted. We will review it shortly.'**
  String get claimSubmittedSuccess;

  /// No description provided for @myUsernameClaims.
  ///
  /// In en, this message translates to:
  /// **'My username claims'**
  String get myUsernameClaims;

  /// No description provided for @noUsernameClaims.
  ///
  /// In en, this message translates to:
  /// **'No username claims yet'**
  String get noUsernameClaims;

  /// No description provided for @claimStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending review'**
  String get claimStatusPending;

  /// No description provided for @claimStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get claimStatusApproved;

  /// No description provided for @claimStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get claimStatusRejected;

  /// No description provided for @viewMyClaims.
  ///
  /// In en, this message translates to:
  /// **'View my claims'**
  String get viewMyClaims;

  /// No description provided for @claimUsernameIfUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Reserved or taken? You can request ownership for review.'**
  String get claimUsernameIfUnavailable;

  /// No description provided for @waitingForThemToAccept.
  ///
  /// In en, this message translates to:
  /// **'Waiting for them to accept'**
  String get waitingForThemToAccept;

  /// No description provided for @websiteURL.
  ///
  /// In en, this message translates to:
  /// **'Website URL'**
  String get websiteURL;

  /// No description provided for @weekendDays.
  ///
  /// In en, this message translates to:
  /// **'Weekend Days'**
  String get weekendDays;

  /// No description provided for @workLocation.
  ///
  /// In en, this message translates to:
  /// **'Work Location'**
  String get workLocation;

  /// No description provided for @yourPROSubscriptionHasExpiredNN.
  ///
  /// In en, this message translates to:
  /// **'Your PRO subscription has expired.\n\n'**
  String get yourPROSubscriptionHasExpiredNN;

  /// No description provided for @yourPROSubscriptionHasExpired.
  ///
  /// In en, this message translates to:
  /// **'Your PRO subscription has expired.'**
  String get yourPROSubscriptionHasExpired;

  /// No description provided for @premiumFeaturesAreCurrentlyDisabled.
  ///
  /// In en, this message translates to:
  /// **'Premium features are currently disabled.'**
  String get premiumFeaturesAreCurrentlyDisabled;

  /// No description provided for @proLinksAreHiddenFromYourPublicProfile.
  ///
  /// In en, this message translates to:
  /// **'Pro links are hidden from your public profile.'**
  String get proLinksAreHiddenFromYourPublicProfile;

  /// No description provided for @yourBusinessDetailsAndDataAreSafe.
  ///
  /// In en, this message translates to:
  /// **'Your business details and data are safe.'**
  String get yourBusinessDetailsAndDataAreSafe;

  /// No description provided for @addCatalogItem.
  ///
  /// In en, this message translates to:
  /// **'Add {label} item'**
  String addCatalogItem(String label);

  /// No description provided for @addAtLeastOneCatalogItem.
  ///
  /// In en, this message translates to:
  /// **'Add at least one {label} item'**
  String addAtLeastOneCatalogItem(String label);

  /// No description provided for @noCatalogItemsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No {label} items available.'**
  String noCatalogItemsAvailable(String label);

  /// No description provided for @noItemsYetAddFirstCatalogItem.
  ///
  /// In en, this message translates to:
  /// **'No items yet. Add your first {label} item.'**
  String noItemsYetAddFirstCatalogItem(String label);

  /// No description provided for @noPublicProfileMatchesQuery.
  ///
  /// In en, this message translates to:
  /// **'No profile matches \"@{query}\".'**
  String noPublicProfileMatchesQuery(String query);

  /// No description provided for @codeWithValue.
  ///
  /// In en, this message translates to:
  /// **'Code: {code}'**
  String codeWithValue(String code);

  /// No description provided for @eInvoice.
  ///
  /// In en, this message translates to:
  /// **'E-Invoice'**
  String get eInvoice;

  /// No description provided for @eInvoiceDetails.
  ///
  /// In en, this message translates to:
  /// **'E-Invoice Details'**
  String get eInvoiceDetails;

  /// No description provided for @eInvoiceVerification.
  ///
  /// In en, this message translates to:
  /// **'Electronic Invoice Verification'**
  String get eInvoiceVerification;

  /// No description provided for @validTaxInvoice.
  ///
  /// In en, this message translates to:
  /// **'Valid Tax Invoice'**
  String get validTaxInvoice;

  /// No description provided for @invalidTaxInvoice.
  ///
  /// In en, this message translates to:
  /// **'Invalid Tax Invoice'**
  String get invalidTaxInvoice;

  /// No description provided for @invoiceRegistered.
  ///
  /// In en, this message translates to:
  /// **'Registered'**
  String get invoiceRegistered;

  /// No description provided for @invoiceNotRegistered.
  ///
  /// In en, this message translates to:
  /// **'Not registered'**
  String get invoiceNotRegistered;

  /// No description provided for @submitVatReport.
  ///
  /// In en, this message translates to:
  /// **'Submit a report'**
  String get submitVatReport;

  /// No description provided for @verifyVatRegistration.
  ///
  /// In en, this message translates to:
  /// **'Verify VAT registration'**
  String get verifyVatRegistration;

  /// No description provided for @invoiceTotalWithTax.
  ///
  /// In en, this message translates to:
  /// **'Invoice total (with tax)'**
  String get invoiceTotalWithTax;

  /// No description provided for @saudiEInvoice.
  ///
  /// In en, this message translates to:
  /// **'Saudi E-Invoice'**
  String get saudiEInvoice;

  /// No description provided for @pointTheCameraAtAnyQRCodeWebsiteWifiOrProduct.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at any QR code — website, Wi‑Fi, product, or BarQody card.'**
  String get pointTheCameraAtAnyQRCodeWebsiteWifiOrProduct;

  /// No description provided for @pointTheCameraAtASaudiEInvoiceQRCode.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a Saudi ZATCA e-invoice QR code.'**
  String get pointTheCameraAtASaudiEInvoiceQRCode;

  /// No description provided for @invalidEInvoiceQRScanAValidZATCAInvoiceQR.
  ///
  /// In en, this message translates to:
  /// **'Invalid e-invoice QR. Scan a valid ZATCA Saudi invoice QR code.'**
  String get invalidEInvoiceQRScanAValidZATCAInvoiceQR;

  /// No description provided for @scannedQr.
  ///
  /// In en, this message translates to:
  /// **'Scanned QR'**
  String get scannedQr;

  /// No description provided for @qrScanResultSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Content detected from the QR code'**
  String get qrScanResultSubtitle;

  /// No description provided for @scannedContent.
  ///
  /// In en, this message translates to:
  /// **'Scanned content'**
  String get scannedContent;

  /// No description provided for @qrTypeWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website / Link'**
  String get qrTypeWebsite;

  /// No description provided for @qrTypeWifi.
  ///
  /// In en, this message translates to:
  /// **'Wi‑Fi'**
  String get qrTypeWifi;

  /// No description provided for @qrTypeEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get qrTypeEmail;

  /// No description provided for @qrTypePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get qrTypePhone;

  /// No description provided for @qrTypeSms.
  ///
  /// In en, this message translates to:
  /// **'SMS'**
  String get qrTypeSms;

  /// No description provided for @qrTypeText.
  ///
  /// In en, this message translates to:
  /// **'Text / Product'**
  String get qrTypeText;

  /// No description provided for @wifiNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network name (SSID)'**
  String get wifiNetwork;

  /// No description provided for @wifiPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get wifiPassword;

  /// No description provided for @wifiSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get wifiSecurity;

  /// No description provided for @openLink.
  ///
  /// In en, this message translates to:
  /// **'Open link'**
  String get openLink;

  /// No description provided for @openEmail.
  ///
  /// In en, this message translates to:
  /// **'Open email'**
  String get openEmail;

  /// No description provided for @callNumber.
  ///
  /// In en, this message translates to:
  /// **'Call number'**
  String get callNumber;

  /// No description provided for @sendSms.
  ///
  /// In en, this message translates to:
  /// **'Send SMS'**
  String get sendSms;

  /// No description provided for @copyContent.
  ///
  /// In en, this message translates to:
  /// **'Copy content'**
  String get copyContent;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedToClipboard;

  /// No description provided for @couldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Could not open this link.'**
  String get couldNotOpenLink;

  /// No description provided for @sellerName.
  ///
  /// In en, this message translates to:
  /// **'Seller name'**
  String get sellerName;

  /// No description provided for @vatRegistrationNumber.
  ///
  /// In en, this message translates to:
  /// **'Tax number'**
  String get vatRegistrationNumber;

  /// No description provided for @invoiceDateTime.
  ///
  /// In en, this message translates to:
  /// **'Invoice date'**
  String get invoiceDateTime;

  /// No description provided for @invoiceTotal.
  ///
  /// In en, this message translates to:
  /// **'Invoice total'**
  String get invoiceTotal;

  /// No description provided for @vatAmount.
  ///
  /// In en, this message translates to:
  /// **'VAT amount'**
  String get vatAmount;

  /// No description provided for @invoiceHash.
  ///
  /// In en, this message translates to:
  /// **'Invoice hash'**
  String get invoiceHash;

  /// No description provided for @copyAllDetails.
  ///
  /// In en, this message translates to:
  /// **'Copy all details'**
  String get copyAllDetails;

  /// No description provided for @zatcaPhase1Invoice.
  ///
  /// In en, this message translates to:
  /// **'ZATCA Phase 1 invoice'**
  String get zatcaPhase1Invoice;

  /// No description provided for @zatcaPhase2Supported.
  ///
  /// In en, this message translates to:
  /// **'ZATCA Phase 2 supported'**
  String get zatcaPhase2Supported;

  /// No description provided for @invitations.
  ///
  /// In en, this message translates to:
  /// **'Invitations'**
  String get invitations;

  /// No description provided for @invitationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send and manage contact invitations'**
  String get invitationsSubtitle;

  /// No description provided for @invitation.
  ///
  /// In en, this message translates to:
  /// **'Invitation'**
  String get invitation;

  /// No description provided for @searchEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get searchEllipsis;

  /// No description provided for @unreadCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} unread'**
  String unreadCountLabel(int count);

  /// No description provided for @unlockBusinessProDescription.
  ///
  /// In en, this message translates to:
  /// **'Unlock customer orders, team attendance, loyalty programs, and more for your business.'**
  String get unlockBusinessProDescription;

  /// No description provided for @received.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get received;

  /// No description provided for @sent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sent;

  /// No description provided for @noInvitationsYet.
  ///
  /// In en, this message translates to:
  /// **'No invitations yet'**
  String get noInvitationsYet;

  /// No description provided for @whenSomeoneInvitesYouItWillShowUpHere.
  ///
  /// In en, this message translates to:
  /// **'When someone invites you, it will show up here.'**
  String get whenSomeoneInvitesYouItWillShowUpHere;

  /// No description provided for @noSentInvitations.
  ///
  /// In en, this message translates to:
  /// **'No sent invitations'**
  String get noSentInvitations;

  /// No description provided for @createInvitationSaveDraftOrSendHint.
  ///
  /// In en, this message translates to:
  /// **'Create an invitation, save as draft, or send to contacts.'**
  String get createInvitationSaveDraftOrSendHint;

  /// No description provided for @noCardsYet.
  ///
  /// In en, this message translates to:
  /// **'No cards yet'**
  String get noCardsYet;

  /// No description provided for @designAnInvitationItWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Design an invitation — it will appear here'**
  String get designAnInvitationItWillAppearHere;

  /// No description provided for @contactsOnBarqody.
  ///
  /// In en, this message translates to:
  /// **'Contacts on Barqody'**
  String get contactsOnBarqody;

  /// No description provided for @inviteToBarqody.
  ///
  /// In en, this message translates to:
  /// **'Invite to Barqody'**
  String get inviteToBarqody;

  /// No description provided for @onBarqody.
  ///
  /// In en, this message translates to:
  /// **'On Barqody'**
  String get onBarqody;

  /// No description provided for @editText.
  ///
  /// In en, this message translates to:
  /// **'Edit text'**
  String get editText;

  /// No description provided for @enterTextHint.
  ///
  /// In en, this message translates to:
  /// **'Enter text…'**
  String get enterTextHint;

  /// No description provided for @qrCodeDataUrlText.
  ///
  /// In en, this message translates to:
  /// **'QR code data (URL / text)'**
  String get qrCodeDataUrlText;

  /// No description provided for @newText.
  ///
  /// In en, this message translates to:
  /// **'New text'**
  String get newText;

  /// No description provided for @draftSavedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Draft saved successfully'**
  String get draftSavedSuccessfully;

  /// No description provided for @myInvitationTemplate.
  ///
  /// In en, this message translates to:
  /// **'My invitation template'**
  String get myInvitationTemplate;

  /// No description provided for @publishTemplate.
  ///
  /// In en, this message translates to:
  /// **'Publish template'**
  String get publishTemplate;

  /// No description provided for @shareDesignForGallery.
  ///
  /// In en, this message translates to:
  /// **'Share this design so other users can use it from the gallery.'**
  String get shareDesignForGallery;

  /// No description provided for @templateName.
  ///
  /// In en, this message translates to:
  /// **'Template name'**
  String get templateName;

  /// No description provided for @publish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get publish;

  /// No description provided for @savedToGallery.
  ///
  /// In en, this message translates to:
  /// **'Saved to gallery'**
  String get savedToGallery;

  /// No description provided for @couldNotSave.
  ///
  /// In en, this message translates to:
  /// **'Could not save'**
  String get couldNotSave;

  /// No description provided for @textLabel.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get textLabel;

  /// No description provided for @infoFieldIconText.
  ///
  /// In en, this message translates to:
  /// **'Info field (icon + text)'**
  String get infoFieldIconText;

  /// No description provided for @logo.
  ///
  /// In en, this message translates to:
  /// **'Logo'**
  String get logo;

  /// No description provided for @photo.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photo;

  /// No description provided for @divider.
  ///
  /// In en, this message translates to:
  /// **'Divider'**
  String get divider;

  /// No description provided for @designInvitation.
  ///
  /// In en, this message translates to:
  /// **'Design invitation'**
  String get designInvitation;

  /// No description provided for @publishForOthers.
  ///
  /// In en, this message translates to:
  /// **'Publish for others'**
  String get publishForOthers;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @redo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get redo;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @bgShort.
  ///
  /// In en, this message translates to:
  /// **'BG'**
  String get bgShort;

  /// No description provided for @photoBg.
  ///
  /// In en, this message translates to:
  /// **'Photo BG'**
  String get photoBg;

  /// No description provided for @rtl.
  ///
  /// In en, this message translates to:
  /// **'RTL'**
  String get rtl;

  /// No description provided for @ltr.
  ///
  /// In en, this message translates to:
  /// **'LTR'**
  String get ltr;

  /// No description provided for @style.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get style;

  /// No description provided for @saveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get saveDraft;

  /// No description provided for @continueInvite.
  ///
  /// In en, this message translates to:
  /// **'Continue · Invite'**
  String get continueInvite;

  /// No description provided for @layerStyle.
  ///
  /// In en, this message translates to:
  /// **'Layer style'**
  String get layerStyle;

  /// No description provided for @font.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get font;

  /// No description provided for @bold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get bold;

  /// No description provided for @italic.
  ///
  /// In en, this message translates to:
  /// **'Italic'**
  String get italic;

  /// No description provided for @icon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get icon;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @qrColor.
  ///
  /// In en, this message translates to:
  /// **'QR color'**
  String get qrColor;

  /// No description provided for @width.
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get width;

  /// No description provided for @height.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get height;

  /// No description provided for @blank.
  ///
  /// In en, this message translates to:
  /// **'Blank'**
  String get blank;

  /// No description provided for @official.
  ///
  /// In en, this message translates to:
  /// **'Official'**
  String get official;

  /// No description provided for @community.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get community;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @noTemplatesForFilter.
  ///
  /// In en, this message translates to:
  /// **'No templates for this filter'**
  String get noTemplatesForFilter;

  /// No description provided for @startFromBlank.
  ///
  /// In en, this message translates to:
  /// **'Start from blank'**
  String get startFromBlank;

  /// No description provided for @noCommunityTemplatesYet.
  ///
  /// In en, this message translates to:
  /// **'No community templates yet'**
  String get noCommunityTemplatesYet;

  /// No description provided for @designAndPublishHint.
  ///
  /// In en, this message translates to:
  /// **'Design a card and tap Publish for others to share it here.'**
  String get designAndPublishHint;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @templateByPublisherUses.
  ///
  /// In en, this message translates to:
  /// **'by {publisher} · {uses} uses'**
  String templateByPublisherUses(String publisher, int uses);

  /// No description provided for @newInvitation.
  ///
  /// In en, this message translates to:
  /// **'New invitation'**
  String get newInvitation;

  /// No description provided for @eventType.
  ///
  /// In en, this message translates to:
  /// **'Event type'**
  String get eventType;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @titleIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Title is required'**
  String get titleIsRequired;

  /// No description provided for @venue.
  ///
  /// In en, this message translates to:
  /// **'Venue'**
  String get venue;

  /// No description provided for @shownOnTheCard.
  ///
  /// In en, this message translates to:
  /// **'Shown on the card'**
  String get shownOnTheCard;

  /// No description provided for @dateAndTime.
  ///
  /// In en, this message translates to:
  /// **'Date & time'**
  String get dateAndTime;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @message.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get message;

  /// No description provided for @optionalNote.
  ///
  /// In en, this message translates to:
  /// **'Optional note'**
  String get optionalNote;

  /// No description provided for @nextCustomizeCard.
  ///
  /// In en, this message translates to:
  /// **'Next · Customize card'**
  String get nextCustomizeCard;

  /// No description provided for @saveAsPng.
  ///
  /// In en, this message translates to:
  /// **'Save as PNG'**
  String get saveAsPng;

  /// No description provided for @saveAsJpg.
  ///
  /// In en, this message translates to:
  /// **'Save as JPG'**
  String get saveAsJpg;

  /// No description provided for @editInvitation.
  ///
  /// In en, this message translates to:
  /// **'Edit invitation'**
  String get editInvitation;

  /// No description provided for @design.
  ///
  /// In en, this message translates to:
  /// **'Design'**
  String get design;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @wallpaper.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper'**
  String get wallpaper;

  /// No description provided for @selectContactsAndSend.
  ///
  /// In en, this message translates to:
  /// **'Select contacts & send'**
  String get selectContactsAndSend;

  /// No description provided for @updateDraft.
  ///
  /// In en, this message translates to:
  /// **'Update draft'**
  String get updateDraft;

  /// No description provided for @saveAsDraft.
  ///
  /// In en, this message translates to:
  /// **'Save as draft'**
  String get saveAsDraft;

  /// No description provided for @wallpaperSelected.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper selected'**
  String get wallpaperSelected;

  /// No description provided for @addWallpaper.
  ///
  /// In en, this message translates to:
  /// **'Add wallpaper'**
  String get addWallpaper;

  /// No description provided for @fillsFullCardBackground.
  ///
  /// In en, this message translates to:
  /// **'Fills the full card background'**
  String get fillsFullCardBackground;

  /// No description provided for @invitationNotFound.
  ///
  /// In en, this message translates to:
  /// **'Invitation not found'**
  String get invitationNotFound;

  /// No description provided for @downloadInvitationCard.
  ///
  /// In en, this message translates to:
  /// **'Download invitation card'**
  String get downloadInvitationCard;

  /// No description provided for @failedToDownloadInvitationCard.
  ///
  /// In en, this message translates to:
  /// **'Failed to download invitation card'**
  String get failedToDownloadInvitationCard;

  /// No description provided for @downloadCard.
  ///
  /// In en, this message translates to:
  /// **'Download card'**
  String get downloadCard;

  /// No description provided for @downloadCardPngJpg.
  ///
  /// In en, this message translates to:
  /// **'Download card (PNG / JPG)'**
  String get downloadCardPngJpg;

  /// No description provided for @notFound.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get notFound;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @savingEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get savingEllipsis;

  /// No description provided for @sentToCount.
  ///
  /// In en, this message translates to:
  /// **'Sent to ({count})'**
  String sentToCount(int count);

  /// No description provided for @usersWhoReceivedInvitation.
  ///
  /// In en, this message translates to:
  /// **'Users who already received this invitation'**
  String get usersWhoReceivedInvitation;

  /// No description provided for @sentTo.
  ///
  /// In en, this message translates to:
  /// **'Sent to'**
  String get sentTo;

  /// No description provided for @noRecipientsOnInvitation.
  ///
  /// In en, this message translates to:
  /// **'No recipients on this invitation.'**
  String get noRecipientsOnInvitation;

  /// No description provided for @phoneContactsPermissionHint.
  ///
  /// In en, this message translates to:
  /// **'Phone contacts need permission to invite people from your address book.'**
  String get phoneContactsPermissionHint;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @failedToLoadContacts.
  ///
  /// In en, this message translates to:
  /// **'Failed to load contacts'**
  String get failedToLoadContacts;

  /// No description provided for @heyImUsingBarqody.
  ///
  /// In en, this message translates to:
  /// **'Hey, I\'m using Barqody — join me: {link}'**
  String heyImUsingBarqody(String link);

  /// No description provided for @invitationSentSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent successfully'**
  String get invitationSentSuccessfully;

  /// No description provided for @inviteMorePeople.
  ///
  /// In en, this message translates to:
  /// **'Invite more people'**
  String get inviteMorePeople;

  /// No description provided for @alreadyInvited.
  ///
  /// In en, this message translates to:
  /// **'Already invited'**
  String get alreadyInvited;

  /// No description provided for @selectContact.
  ///
  /// In en, this message translates to:
  /// **'Select contact'**
  String get selectContact;

  /// No description provided for @draft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draft;

  /// No description provided for @searchNameOrNumber.
  ///
  /// In en, this message translates to:
  /// **'Search name or number'**
  String get searchNameOrNumber;

  /// No description provided for @noContactsFound.
  ///
  /// In en, this message translates to:
  /// **'No contacts found'**
  String get noContactsFound;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResults;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @selectContactsToSend.
  ///
  /// In en, this message translates to:
  /// **'Select contacts to send'**
  String get selectContactsToSend;

  /// No description provided for @sendInvitationCount.
  ///
  /// In en, this message translates to:
  /// **'Send invitation ({count})'**
  String sendInvitationCount(int count);

  /// No description provided for @notOnBarqody.
  ///
  /// In en, this message translates to:
  /// **'Not on Barqody'**
  String get notOnBarqody;

  /// No description provided for @invite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get invite;

  /// No description provided for @untitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get untitled;

  /// No description provided for @pleaseEnterValidPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid phone number'**
  String get pleaseEnterValidPhoneNumber;

  /// No description provided for @barqodyWillSendOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number to log in or create a new digital identity.'**
  String get barqodyWillSendOtp;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @tooShort.
  ///
  /// In en, this message translates to:
  /// **'Too short'**
  String get tooShort;

  /// No description provided for @chooseACountry.
  ///
  /// In en, this message translates to:
  /// **'Choose a country'**
  String get chooseACountry;

  /// No description provided for @searchCountry.
  ///
  /// In en, this message translates to:
  /// **'Search for country'**
  String get searchCountry;

  /// No description provided for @selectCountryHelper.
  ///
  /// In en, this message translates to:
  /// **'Select your country so we can show the right options for your region.'**
  String get selectCountryHelper;

  /// No description provided for @searchCategory.
  ///
  /// In en, this message translates to:
  /// **'Search for category'**
  String get searchCategory;

  /// No description provided for @selectCategoryHelper.
  ///
  /// In en, this message translates to:
  /// **'Select the category that best describes your business.'**
  String get selectCategoryHelper;

  /// No description provided for @noCategoriesFound.
  ///
  /// In en, this message translates to:
  /// **'No categories found'**
  String get noCategoriesFound;

  /// No description provided for @noCountriesFound.
  ///
  /// In en, this message translates to:
  /// **'No countries found'**
  String get noCountriesFound;

  /// No description provided for @pleaseEnter6DigitCode.
  ///
  /// In en, this message translates to:
  /// **'Please enter the 6-digit code'**
  String get pleaseEnter6DigitCode;

  /// No description provided for @verificationTokenMissing.
  ///
  /// In en, this message translates to:
  /// **'Verification token missing. Please go back and try again.'**
  String get verificationTokenMissing;

  /// No description provided for @verifyingYourNumber.
  ///
  /// In en, this message translates to:
  /// **'Verifying your number'**
  String get verifyingYourNumber;

  /// No description provided for @enterTheCodeSentTo.
  ///
  /// In en, this message translates to:
  /// **'Enter the code sent to'**
  String get enterTheCodeSentTo;

  /// No description provided for @wrongNumber.
  ///
  /// In en, this message translates to:
  /// **'Wrong number?'**
  String get wrongNumber;

  /// No description provided for @forTesting.
  ///
  /// In en, this message translates to:
  /// **'For testing'**
  String get forTesting;

  /// No description provided for @enter6DigitCode.
  ///
  /// In en, this message translates to:
  /// **'Enter 6-digit code'**
  String get enter6DigitCode;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @resendCodeIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {time}'**
  String resendCodeIn(String time);

  /// No description provided for @profileInfo.
  ///
  /// In en, this message translates to:
  /// **'Profile info'**
  String get profileInfo;

  /// No description provided for @pleaseProvideNameAndPhoto.
  ///
  /// In en, this message translates to:
  /// **'Please provide your name and an optional profile photo'**
  String get pleaseProvideNameAndPhoto;

  /// No description provided for @typeYourNameHere.
  ///
  /// In en, this message translates to:
  /// **'Type your name here'**
  String get typeYourNameHere;

  /// No description provided for @nameIsTooShort.
  ///
  /// In en, this message translates to:
  /// **'Name is too short'**
  String get nameIsTooShort;

  /// No description provided for @present.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get present;

  /// No description provided for @absent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get absent;

  /// No description provided for @partial.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get partial;

  /// No description provided for @presentUpper.
  ///
  /// In en, this message translates to:
  /// **'PRESENT'**
  String get presentUpper;

  /// No description provided for @absentUpper.
  ///
  /// In en, this message translates to:
  /// **'ABSENT'**
  String get absentUpper;

  /// No description provided for @attendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendance;

  /// No description provided for @todaysAttendance.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Attendance'**
  String get todaysAttendance;

  /// No description provided for @employees.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get employees;

  /// No description provided for @removeEmployeeFromTeam.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from your team?'**
  String removeEmployeeFromTeam(String name);

  /// No description provided for @sunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get sunday;

  /// No description provided for @monday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get monday;

  /// No description provided for @tuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get tuesday;

  /// No description provided for @wednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get wednesday;

  /// No description provided for @thursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get thursday;

  /// No description provided for @friday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get friday;

  /// No description provided for @saturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get saturday;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @billing.
  ///
  /// In en, this message translates to:
  /// **'Billing'**
  String get billing;

  /// No description provided for @appTitleFull.
  ///
  /// In en, this message translates to:
  /// **'BarQody - Digital Business Card'**
  String get appTitleFull;

  /// No description provided for @contactsPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Contacts permission is required to find people you know.'**
  String get contactsPermissionRequired;

  /// No description provided for @heyJoinMeOnBarqody.
  ///
  /// In en, this message translates to:
  /// **'Hey {name}! Join me on Barqody: {link}'**
  String heyJoinMeOnBarqody(String name, String link);

  /// No description provided for @noResultsForQuery.
  ///
  /// In en, this message translates to:
  /// **'No results for \"{query}\"'**
  String noResultsForQuery(String query);

  /// No description provided for @savedContact.
  ///
  /// In en, this message translates to:
  /// **'Saved contact'**
  String get savedContact;

  /// No description provided for @thisIsYou.
  ///
  /// In en, this message translates to:
  /// **'This is you'**
  String get thisIsYou;

  /// No description provided for @viewingOwnProfile.
  ///
  /// In en, this message translates to:
  /// **'You are viewing your own profile'**
  String get viewingOwnProfile;

  /// No description provided for @openMyCard.
  ///
  /// In en, this message translates to:
  /// **'Open my card'**
  String get openMyCard;

  /// No description provided for @checkOutThisProfile.
  ///
  /// In en, this message translates to:
  /// **'Check out this profile: {link}'**
  String checkOutThisProfile(String link);

  /// No description provided for @enrolled.
  ///
  /// In en, this message translates to:
  /// **'Enrolled'**
  String get enrolled;

  /// No description provided for @rewardsForName.
  ///
  /// In en, this message translates to:
  /// **'Rewards for {name}'**
  String rewardsForName(String name);

  /// No description provided for @enrollCustomerInRewardsHint.
  ///
  /// In en, this message translates to:
  /// **'Enroll {name} in your business rewards programs.'**
  String enrollCustomerInRewardsHint(String name);

  /// No description provided for @enroll.
  ///
  /// In en, this message translates to:
  /// **'Enroll'**
  String get enroll;

  /// No description provided for @program.
  ///
  /// In en, this message translates to:
  /// **'Program'**
  String get program;

  /// No description provided for @deleteCategoryNamed.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String deleteCategoryNamed(String name);

  /// No description provided for @optionsForName.
  ///
  /// In en, this message translates to:
  /// **'Options for {name}'**
  String optionsForName(String name);

  /// No description provided for @removeFromContacts.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\" from your contacts?'**
  String removeFromContacts(String name);

  /// No description provided for @contactRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed.'**
  String contactRemoved(String name);

  /// No description provided for @labelCapturedProcessing.
  ///
  /// In en, this message translates to:
  /// **'{label} captured. Processing...'**
  String labelCapturedProcessing(String label);

  /// No description provided for @switchedToAccount.
  ///
  /// In en, this message translates to:
  /// **'Switched to {name}'**
  String switchedToAccount(String name);

  /// No description provided for @device.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get device;

  /// No description provided for @lastActiveAgo.
  ///
  /// In en, this message translates to:
  /// **'Last active {time} ago'**
  String lastActiveAgo(String time);

  /// No description provided for @lastActiveAt.
  ///
  /// In en, this message translates to:
  /// **'Last active {time}'**
  String lastActiveAt(String time);

  /// No description provided for @thisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get thisDevice;

  /// No description provided for @thisDeviceWithName.
  ///
  /// In en, this message translates to:
  /// **'This device · {name}'**
  String thisDeviceWithName(String name);

  /// No description provided for @shiftRange.
  ///
  /// In en, this message translates to:
  /// **'Shift {start} - {end}'**
  String shiftRange(String start, String end);

  /// No description provided for @todayWithDate.
  ///
  /// In en, this message translates to:
  /// **'Today • {date}'**
  String todayWithDate(String date);

  /// No description provided for @checkInColon.
  ///
  /// In en, this message translates to:
  /// **'Check-in:'**
  String get checkInColon;

  /// No description provided for @checkOutColon.
  ///
  /// In en, this message translates to:
  /// **'Check-out:'**
  String get checkOutColon;

  /// No description provided for @youJoinedBusiness.
  ///
  /// In en, this message translates to:
  /// **'You joined {name}'**
  String youJoinedBusiness(String name);

  /// No description provided for @shiftLabel.
  ///
  /// In en, this message translates to:
  /// **'Shift: {start} - {end}'**
  String shiftLabel(String start, String end);

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failed;

  /// No description provided for @created.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get created;

  /// No description provided for @stampsForReward.
  ///
  /// In en, this message translates to:
  /// **'{count} stamps for reward'**
  String stampsForReward(int count);

  /// No description provided for @stampsRequiredCount.
  ///
  /// In en, this message translates to:
  /// **'{count} stamps required'**
  String stampsRequiredCount(int count);

  /// No description provided for @stampsProgress.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total} Stamps'**
  String stampsProgress(int current, int total);

  /// No description provided for @businessLabel.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get businessLabel;

  /// No description provided for @businesses.
  ///
  /// In en, this message translates to:
  /// **'Businesses'**
  String get businesses;

  /// No description provided for @programsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} programs'**
  String programsCount(int count);

  /// No description provided for @programCountOne.
  ///
  /// In en, this message translates to:
  /// **'{count} program'**
  String programCountOne(int count);

  /// No description provided for @visitBusinessToCollectStamps.
  ///
  /// In en, this message translates to:
  /// **'Visit {name} to collect stamps'**
  String visitBusinessToCollectStamps(String name);

  /// No description provided for @statusUpdatedTo.
  ///
  /// In en, this message translates to:
  /// **'Status updated to {status}'**
  String statusUpdatedTo(String status);

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @items.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get items;

  /// No description provided for @noStatusOrders.
  ///
  /// In en, this message translates to:
  /// **'No {status} orders'**
  String noStatusOrders(String status);

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @catalog.
  ///
  /// In en, this message translates to:
  /// **'Catalog'**
  String get catalog;

  /// No description provided for @products.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get products;

  /// No description provided for @services.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get services;

  /// No description provided for @newMenuOrder.
  ///
  /// In en, this message translates to:
  /// **'New Menu Order'**
  String get newMenuOrder;

  /// No description provided for @newServiceOrder.
  ///
  /// In en, this message translates to:
  /// **'New Service Order'**
  String get newServiceOrder;

  /// No description provided for @newCatalogOrder.
  ///
  /// In en, this message translates to:
  /// **'New Catalog Order'**
  String get newCatalogOrder;

  /// No description provided for @newProductOrder.
  ///
  /// In en, this message translates to:
  /// **'New Product Order'**
  String get newProductOrder;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @free.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get free;

  /// No description provided for @itemCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String itemCount(int count);

  /// No description provided for @totalRs.
  ///
  /// In en, this message translates to:
  /// **'Total: Rs {amount}'**
  String totalRs(String amount);

  /// No description provided for @orderPlacedWith.
  ///
  /// In en, this message translates to:
  /// **'Order placed with {name}!'**
  String orderPlacedWith(String name);

  /// No description provided for @bookedWith.
  ///
  /// In en, this message translates to:
  /// **'Booked {item} with {name}!'**
  String bookedWith(String item, String name);

  /// No description provided for @bookItem.
  ///
  /// In en, this message translates to:
  /// **'Book {name}'**
  String bookItem(String name);

  /// No description provided for @appliedDesign.
  ///
  /// In en, this message translates to:
  /// **'Applied \"{name}\" design'**
  String appliedDesign(String name);

  /// No description provided for @appliedTemplate.
  ///
  /// In en, this message translates to:
  /// **'Applied \"{name}\" template'**
  String appliedTemplate(String name);

  /// No description provided for @myCard.
  ///
  /// In en, this message translates to:
  /// **'My Card'**
  String get myCard;

  /// No description provided for @egWorkEvents.
  ///
  /// In en, this message translates to:
  /// **'e.g. Work, Events'**
  String get egWorkEvents;

  /// No description provided for @subtitle.
  ///
  /// In en, this message translates to:
  /// **'Subtitle'**
  String get subtitle;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @cordiallyInvites.
  ///
  /// In en, this message translates to:
  /// **'Cordially invites'**
  String get cordiallyInvites;

  /// No description provided for @yourEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Your event title'**
  String get yourEventTitle;

  /// No description provided for @guestNameAppearsOnInvite.
  ///
  /// In en, this message translates to:
  /// **'Guest name appears when they open this invite'**
  String get guestNameAppearsOnInvite;

  /// No description provided for @hostedBy.
  ///
  /// In en, this message translates to:
  /// **'Hosted by {name}'**
  String hostedBy(String name);

  /// No description provided for @scanToOpen.
  ///
  /// In en, this message translates to:
  /// **'Scan to open'**
  String get scanToOpen;

  /// No description provided for @tapToEdit.
  ///
  /// In en, this message translates to:
  /// **'Tap to edit'**
  String get tapToEdit;

  /// No description provided for @enterYourPlatformUsername.
  ///
  /// In en, this message translates to:
  /// **'Enter your {platform} username'**
  String enterYourPlatformUsername(String platform);

  /// No description provided for @onboardingShareDescription.
  ///
  /// In en, this message translates to:
  /// **'Share your digital business card instantly with a QR code or link — no paper needed.'**
  String get onboardingShareDescription;

  /// No description provided for @onboardingUpToDateDescription.
  ///
  /// In en, this message translates to:
  /// **'Keep your contact details always up to date. One change updates everywhere.'**
  String get onboardingUpToDateDescription;

  /// No description provided for @onboardingSmartCaptureDescription.
  ///
  /// In en, this message translates to:
  /// **'Capture contacts from paper cards and event badges with your camera.'**
  String get onboardingSmartCaptureDescription;

  /// No description provided for @pkrPerMonth.
  ///
  /// In en, this message translates to:
  /// **'PKR {amount}/month'**
  String pkrPerMonth(String amount);

  /// No description provided for @monthsFree.
  ///
  /// In en, this message translates to:
  /// **'{count} months free'**
  String monthsFree(int count);

  /// No description provided for @unlimitedAiScans.
  ///
  /// In en, this message translates to:
  /// **'Unlimited AI scans'**
  String get unlimitedAiScans;

  /// No description provided for @analyticsAndInsights.
  ///
  /// In en, this message translates to:
  /// **'Analytics and insights'**
  String get analyticsAndInsights;

  /// No description provided for @completeProfileVisibility.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile for better visibility'**
  String get completeProfileVisibility;

  /// No description provided for @greatProfileComplete.
  ///
  /// In en, this message translates to:
  /// **'Great! Your profile looks complete'**
  String get greatProfileComplete;

  /// No description provided for @copiedTypeToClipboard.
  ///
  /// In en, this message translates to:
  /// **'{type} copied to clipboard'**
  String copiedTypeToClipboard(String type);

  /// No description provided for @stampType.
  ///
  /// In en, this message translates to:
  /// **'Stamp'**
  String get stampType;

  /// No description provided for @bothType.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get bothType;

  /// No description provided for @industryTechnology.
  ///
  /// In en, this message translates to:
  /// **'Technology'**
  String get industryTechnology;

  /// No description provided for @industryRetail.
  ///
  /// In en, this message translates to:
  /// **'Retail'**
  String get industryRetail;

  /// No description provided for @industryHealthcare.
  ///
  /// In en, this message translates to:
  /// **'Healthcare'**
  String get industryHealthcare;

  /// No description provided for @industryEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get industryEducation;

  /// No description provided for @industryHospitality.
  ///
  /// In en, this message translates to:
  /// **'Hospitality'**
  String get industryHospitality;

  /// No description provided for @industryFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get industryFinance;

  /// No description provided for @industryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get industryOther;

  /// No description provided for @industryEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get industryEntertainment;

  /// No description provided for @accountAlreadyLoggedInOnDevice.
  ///
  /// In en, this message translates to:
  /// **'This account is already logged in on this device'**
  String get accountAlreadyLoggedInOnDevice;

  /// No description provided for @deviceLoggedOutFromLinkedDevices.
  ///
  /// In en, this message translates to:
  /// **'This device was logged out from Linked devices'**
  String get deviceLoggedOutFromLinkedDevices;

  /// No description provided for @selectContactsToSendOrSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Select contacts to send, or save as draft'**
  String get selectContactsToSendOrSaveDraft;

  /// No description provided for @templatePublishedOthersCanUse.
  ///
  /// In en, this message translates to:
  /// **'Template published! Others can use it now.'**
  String get templatePublishedOthersCanUse;

  /// No description provided for @subscriptionRequestSubmittedOn.
  ///
  /// In en, this message translates to:
  /// **'Your {plan} request is submitted. We\'ll notify you once reviewed.'**
  String subscriptionRequestSubmittedOn(String plan);

  /// No description provided for @lng.
  ///
  /// In en, this message translates to:
  /// **'Lng'**
  String get lng;

  /// No description provided for @enterField.
  ///
  /// In en, this message translates to:
  /// **'Enter {label}'**
  String enterField(String label);

  /// No description provided for @chooseATemplate.
  ///
  /// In en, this message translates to:
  /// **'Choose a template'**
  String get chooseATemplate;

  /// No description provided for @cardSavedToGallery.
  ///
  /// In en, this message translates to:
  /// **'Card saved to gallery'**
  String get cardSavedToGallery;

  /// No description provided for @couldNotSaveCheckGalleryPermission.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Check gallery permission.'**
  String get couldNotSaveCheckGalleryPermission;

  /// No description provided for @failedToLoadContactsWithError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load contacts: {error}'**
  String failedToLoadContactsWithError(String error);

  /// No description provided for @phoneNumberHintExample.
  ///
  /// In en, this message translates to:
  /// **'+1 (555) 123-4567'**
  String get phoneNumberHintExample;

  /// No description provided for @httpsExampleHint.
  ///
  /// In en, this message translates to:
  /// **'https://example.com'**
  String get httpsExampleHint;

  /// No description provided for @egCoffeeClub.
  ///
  /// In en, this message translates to:
  /// **'e.g. Coffee Club'**
  String get egCoffeeClub;

  /// No description provided for @egBuy10Get1Free.
  ///
  /// In en, this message translates to:
  /// **'e.g. Buy 10 Get 1 Free'**
  String get egBuy10Get1Free;

  /// No description provided for @openingMockLink.
  ///
  /// In en, this message translates to:
  /// **'Opening mock link: {url}'**
  String openingMockLink(String url);

  /// No description provided for @saudiEInvoiceShareHeader.
  ///
  /// In en, this message translates to:
  /// **'Saudi E-Invoice'**
  String get saudiEInvoiceShareHeader;

  /// No description provided for @sellerColon.
  ///
  /// In en, this message translates to:
  /// **'Seller: {name}'**
  String sellerColon(String name);

  /// No description provided for @vatColon.
  ///
  /// In en, this message translates to:
  /// **'VAT: {value}'**
  String vatColon(String value);

  /// No description provided for @totalColon.
  ///
  /// In en, this message translates to:
  /// **'Total: {value}'**
  String totalColon(String value);

  /// No description provided for @dateColon.
  ///
  /// In en, this message translates to:
  /// **'Date: {value}'**
  String dateColon(String value);

  /// No description provided for @rsAmount.
  ///
  /// In en, this message translates to:
  /// **'Rs {amount}'**
  String rsAmount(String amount);

  /// No description provided for @customizeCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Customize card'**
  String get customizeCardTitle;

  /// No description provided for @quickEdit.
  ///
  /// In en, this message translates to:
  /// **'Quick Edit'**
  String get quickEdit;

  /// No description provided for @saveProgram.
  ///
  /// In en, this message translates to:
  /// **'Save Program'**
  String get saveProgram;

  /// No description provided for @promoTitle.
  ///
  /// In en, this message translates to:
  /// **'Promo title'**
  String get promoTitle;

  /// No description provided for @stampShape.
  ///
  /// In en, this message translates to:
  /// **'Stamp shape'**
  String get stampShape;

  /// No description provided for @circle.
  ///
  /// In en, this message translates to:
  /// **'Circle'**
  String get circle;

  /// No description provided for @square.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get square;

  /// No description provided for @emptyStampIcon.
  ///
  /// In en, this message translates to:
  /// **'Empty stamp icon'**
  String get emptyStampIcon;

  /// No description provided for @loyaltyProgramSaved.
  ///
  /// In en, this message translates to:
  /// **'Loyalty program saved'**
  String get loyaltyProgramSaved;

  /// No description provided for @myLoyaltyTemplate.
  ///
  /// In en, this message translates to:
  /// **'My loyalty template'**
  String get myLoyaltyTemplate;

  /// No description provided for @noLoyaltyTemplatesFound.
  ///
  /// In en, this message translates to:
  /// **'No templates found'**
  String get noLoyaltyTemplatesFound;

  /// No description provided for @loyaltyTextLayer.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get loyaltyTextLayer;

  /// No description provided for @loyaltyImageLayer.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get loyaltyImageLayer;

  /// No description provided for @syncContacts.
  ///
  /// In en, this message translates to:
  /// **'Sync contacts'**
  String get syncContacts;

  /// No description provided for @syncContactsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Upload your address book to identify callers'**
  String get syncContactsSubtitle;

  /// No description provided for @syncContactsTitle.
  ///
  /// In en, this message translates to:
  /// **'Find people you know'**
  String get syncContactsTitle;

  /// No description provided for @syncContactsDisclosure.
  ///
  /// In en, this message translates to:
  /// **'Barqody uses your contacts to identify names for phone numbers, like caller ID. Your address book is uploaded securely and you can skip this step.'**
  String get syncContactsDisclosure;

  /// No description provided for @allowAndSync.
  ///
  /// In en, this message translates to:
  /// **'Allow and sync'**
  String get allowAndSync;

  /// No description provided for @syncingContacts.
  ///
  /// In en, this message translates to:
  /// **'Uploading contacts…'**
  String get syncingContacts;

  /// No description provided for @contactsSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sync contacts. Please try again.'**
  String get contactsSyncFailed;

  /// No description provided for @contactsPermissionDeniedOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Contacts access is turned off. Enable it in Settings to sync.'**
  String get contactsPermissionDeniedOpenSettings;

  /// No description provided for @contactsSyncedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} contacts uploaded'**
  String contactsSyncedCount(int count);

  /// No description provided for @callerIdTitle.
  ///
  /// In en, this message translates to:
  /// **'Caller ID'**
  String get callerIdTitle;

  /// No description provided for @callerIdSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show names on incoming calls'**
  String get callerIdSubtitle;

  /// No description provided for @callerIdDisclosure.
  ///
  /// In en, this message translates to:
  /// **'When someone calls, Barqody can show their name over the call screen using names saved by the community.'**
  String get callerIdDisclosure;

  /// No description provided for @callerIdMajorityHint.
  ///
  /// In en, this message translates to:
  /// **'If 10 people saved a number as Ali and 5 saved Ali Shaikh, the call overlay shows Ali.'**
  String get callerIdMajorityHint;

  /// No description provided for @callerIdEnable.
  ///
  /// In en, this message translates to:
  /// **'Identify incoming calls'**
  String get callerIdEnable;

  /// No description provided for @callerIdEnabled.
  ///
  /// In en, this message translates to:
  /// **'Caller ID overlay is on'**
  String get callerIdEnabled;

  /// No description provided for @callerIdDisabled.
  ///
  /// In en, this message translates to:
  /// **'Turn on to identify unknown callers'**
  String get callerIdDisabled;

  /// No description provided for @callerIdPhonePermission.
  ///
  /// In en, this message translates to:
  /// **'Phone and call log access'**
  String get callerIdPhonePermission;

  /// No description provided for @callerIdOverlayPermission.
  ///
  /// In en, this message translates to:
  /// **'Display over other apps'**
  String get callerIdOverlayPermission;

  /// No description provided for @callerIdScreeningRole.
  ///
  /// In en, this message translates to:
  /// **'Set as caller ID / spam app'**
  String get callerIdScreeningRole;

  /// No description provided for @callerIdPermissionNeeded.
  ///
  /// In en, this message translates to:
  /// **'Required to identify incoming calls'**
  String get callerIdPermissionNeeded;

  /// No description provided for @callerIdAndroidOnly.
  ///
  /// In en, this message translates to:
  /// **'Incoming-call name overlay is available on Android. iOS does not allow apps to draw over the Phone screen.'**
  String get callerIdAndroidOnly;

  /// No description provided for @grantPermission.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get grantPermission;

  /// No description provided for @quickAddLinksTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your links'**
  String get quickAddLinksTitle;

  /// No description provided for @quickAddLinksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add your social and contact links so people can connect with you easily. You can always add more later.'**
  String get quickAddLinksSubtitle;

  /// No description provided for @quickAddAddAnotherLink.
  ///
  /// In en, this message translates to:
  /// **'Add another link'**
  String get quickAddAddAnotherLink;

  /// No description provided for @quickAddEmptyCatalog.
  ///
  /// In en, this message translates to:
  /// **'No quick links available yet. You can skip and add them later from Links.'**
  String get quickAddEmptyCatalog;

  /// No description provided for @chatCouldNotTranslate.
  ///
  /// In en, this message translates to:
  /// **'Could not translate'**
  String get chatCouldNotTranslate;

  /// No description provided for @voiceTranslateMicDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission is needed to translate voice notes.'**
  String get voiceTranslateMicDenied;

  /// No description provided for @voiceTranslateUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition isn\'t available on this device.'**
  String get voiceTranslateUnsupported;

  /// No description provided for @voiceTranslateNoSpeech.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t make out any speech. Try again with the volume up.'**
  String get voiceTranslateNoSpeech;

  /// No description provided for @quickAddCatalogError.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t load your links. Check your connection and try again.'**
  String get quickAddCatalogError;

  /// No description provided for @quickAddSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t save your links. Please try again.'**
  String get quickAddSaveFailed;

  /// No description provided for @pleaseEnterAValidUrl.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid URL'**
  String get pleaseEnterAValidUrl;

  /// No description provided for @documents.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documents;

  /// No description provided for @addDocument.
  ///
  /// In en, this message translates to:
  /// **'Add document'**
  String get addDocument;

  /// No description provided for @uploadDocument.
  ///
  /// In en, this message translates to:
  /// **'Upload document'**
  String get uploadDocument;

  /// No description provided for @changeDocument.
  ///
  /// In en, this message translates to:
  /// **'Change document'**
  String get changeDocument;

  /// No description provided for @tapToUploadDocument.
  ///
  /// In en, this message translates to:
  /// **'Tap to upload a file'**
  String get tapToUploadDocument;

  /// No description provided for @pleaseUploadADocument.
  ///
  /// In en, this message translates to:
  /// **'Please upload a document or image'**
  String get pleaseUploadADocument;

  /// No description provided for @pleaseEnterDocumentName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a document name'**
  String get pleaseEnterDocumentName;

  /// No description provided for @viewDocument.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get viewDocument;

  /// No description provided for @noDocumentsYet.
  ///
  /// In en, this message translates to:
  /// **'No documents yet. Upload a certificate, degree, agreement, or any file.'**
  String get noDocumentsYet;

  /// No description provided for @noDocumentsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No documents available.'**
  String get noDocumentsAvailable;

  /// No description provided for @documentName.
  ///
  /// In en, this message translates to:
  /// **'Document name'**
  String get documentName;

  /// No description provided for @setCustomIcon.
  ///
  /// In en, this message translates to:
  /// **'Set custom icon'**
  String get setCustomIcon;

  /// No description provided for @useFileTypeIcon.
  ///
  /// In en, this message translates to:
  /// **'Use PDF / Word icon'**
  String get useFileTypeIcon;

  /// No description provided for @thisProfileIsPrivate.
  ///
  /// In en, this message translates to:
  /// **'This profile is private'**
  String get thisProfileIsPrivate;

  /// No description provided for @privateProfileHint.
  ///
  /// In en, this message translates to:
  /// **'Send a request to view their profile. You\'ll be notified when they accept.'**
  String get privateProfileHint;

  /// No description provided for @requestToView.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get requestToView;

  /// No description provided for @requested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get requested;

  /// No description provided for @followRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get followRequestSent;

  /// No description provided for @couldNotSendFollowRequest.
  ///
  /// In en, this message translates to:
  /// **'Could not send request'**
  String get couldNotSendFollowRequest;

  /// No description provided for @followRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Follow request'**
  String get followRequestTitle;

  /// No description provided for @followRequestBody.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to view your profile'**
  String followRequestBody(String name);

  /// No description provided for @followRequestAcceptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Request accepted'**
  String get followRequestAcceptedTitle;

  /// No description provided for @followRequestAcceptedBody.
  ///
  /// In en, this message translates to:
  /// **'{name} accepted your request'**
  String followRequestAcceptedBody(String name);

  /// No description provided for @requestAccepted.
  ///
  /// In en, this message translates to:
  /// **'Request accepted'**
  String get requestAccepted;

  /// No description provided for @removeAccess.
  ///
  /// In en, this message translates to:
  /// **'Remove access'**
  String get removeAccess;

  /// No description provided for @profileTabApps.
  ///
  /// In en, this message translates to:
  /// **'Apps'**
  String get profileTabApps;

  /// No description provided for @profileTabGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get profileTabGallery;

  /// No description provided for @appsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Start your digital card'**
  String get appsEmpty;

  /// No description provided for @appsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add WhatsApp, Instagram, and more — all on your card.'**
  String get appsEmptySubtitle;

  /// No description provided for @appsEmptyVisitor.
  ///
  /// In en, this message translates to:
  /// **'No links yet'**
  String get appsEmptyVisitor;

  /// No description provided for @appsEmptyVisitorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This profile hasn’t added any apps or links.'**
  String get appsEmptyVisitorSubtitle;

  /// No description provided for @galleryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No photos yet'**
  String get galleryEmpty;

  /// No description provided for @galleryEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Photos from this profile will show up here.'**
  String get galleryEmptySubtitle;

  /// No description provided for @galleryEmptyOwner.
  ///
  /// In en, this message translates to:
  /// **'Add photos to show on your public profile'**
  String get galleryEmptyOwner;

  /// No description provided for @addToGallery.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get addToGallery;

  /// No description provided for @deletePhoto.
  ///
  /// In en, this message translates to:
  /// **'Delete photo'**
  String get deletePhoto;

  /// No description provided for @deletePhotoConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove this photo from your gallery?'**
  String get deletePhotoConfirm;

  /// No description provided for @photoAdded.
  ///
  /// In en, this message translates to:
  /// **'Photo added to gallery'**
  String get photoAdded;

  /// No description provided for @photosAdded.
  ///
  /// In en, this message translates to:
  /// **'{count} photos added to gallery'**
  String photosAdded(int count);

  /// No description provided for @couldNotAddPhotos.
  ///
  /// In en, this message translates to:
  /// **'Could not add photos'**
  String get couldNotAddPhotos;

  /// No description provided for @couldNotDeletePhoto.
  ///
  /// In en, this message translates to:
  /// **'Could not delete photo'**
  String get couldNotDeletePhoto;

  /// No description provided for @galleryMaxReached.
  ///
  /// In en, this message translates to:
  /// **'Gallery can have up to {count} photos'**
  String galleryMaxReached(int count);

  /// No description provided for @noInternetConnection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get noInternetConnection;

  /// No description provided for @pleaseCheckYourConnection.
  ///
  /// In en, this message translates to:
  /// **'Please check your connection'**
  String get pleaseCheckYourConnection;

  /// No description provided for @attendanceReport.
  ///
  /// In en, this message translates to:
  /// **'Attendance Report'**
  String get attendanceReport;

  /// No description provided for @attendanceReportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Days present, hours worked & off days'**
  String get attendanceReportSubtitle;

  /// No description provided for @viewFullReport.
  ///
  /// In en, this message translates to:
  /// **'View full report'**
  String get viewFullReport;

  /// No description provided for @totalHours.
  ///
  /// In en, this message translates to:
  /// **'Total Hours'**
  String get totalHours;

  /// No description provided for @workingDays.
  ///
  /// In en, this message translates to:
  /// **'Working Days'**
  String get workingDays;

  /// No description provided for @offDays.
  ///
  /// In en, this message translates to:
  /// **'Off Days'**
  String get offDays;

  /// No description provided for @dailyBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Attendance Calendar'**
  String get dailyBreakdown;

  /// No description provided for @avgHoursPerDay.
  ///
  /// In en, this message translates to:
  /// **'Avg. hours/day'**
  String get avgHoursPerDay;

  /// No description provided for @statusWeekend.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get statusWeekend;

  /// No description provided for @statusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get statusUpcoming;

  /// No description provided for @noCheckOutYet.
  ///
  /// In en, this message translates to:
  /// **'No check-out yet'**
  String get noCheckOutYet;

  /// No description provided for @noAttendanceDataForMonth.
  ///
  /// In en, this message translates to:
  /// **'No attendance data for this month'**
  String get noAttendanceDataForMonth;

  /// No description provided for @scheduledOffDay.
  ///
  /// In en, this message translates to:
  /// **'Scheduled off day'**
  String get scheduledOffDay;

  /// No description provided for @attendanceRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get attendanceRate;

  /// No description provided for @hoursMinutesFormat.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String hoursMinutesFormat(int hours, int minutes);

  /// No description provided for @itemNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Any special request? (optional)'**
  String get itemNoteHint;

  /// No description provided for @drawsTitle.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get drawsTitle;

  /// No description provided for @drawsMyDrawsTitle.
  ///
  /// In en, this message translates to:
  /// **'My Draws'**
  String get drawsMyDrawsTitle;

  /// No description provided for @drawsNearYouTitle.
  ///
  /// In en, this message translates to:
  /// **'Draws near you'**
  String get drawsNearYouTitle;

  /// No description provided for @drawsHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Draws'**
  String get drawsHubTitle;

  /// No description provided for @drawsHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Giveaways, quiz, vote and more'**
  String get drawsHubSubtitle;

  /// No description provided for @drawsTabActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get drawsTabActive;

  /// No description provided for @drawsTabEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get drawsTabEnded;

  /// No description provided for @drawsTabDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get drawsTabDraft;

  /// No description provided for @drawsTabJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get drawsTabJoined;

  /// No description provided for @drawsTabWon.
  ///
  /// In en, this message translates to:
  /// **'Won'**
  String get drawsTabWon;

  /// No description provided for @drawsNoDrawsYet.
  ///
  /// In en, this message translates to:
  /// **'No draws yet'**
  String get drawsNoDrawsYet;

  /// No description provided for @drawsNotFound.
  ///
  /// In en, this message translates to:
  /// **'Draw not found'**
  String get drawsNotFound;

  /// No description provided for @drawsDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Draw detail'**
  String get drawsDetailTitle;

  /// No description provided for @drawsRulesLink.
  ///
  /// In en, this message translates to:
  /// **'Rules ›'**
  String get drawsRulesLink;

  /// No description provided for @drawsReportTooltip.
  ///
  /// In en, this message translates to:
  /// **'Report draw'**
  String get drawsReportTooltip;

  /// No description provided for @drawsRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Draw rules'**
  String get drawsRulesTitle;

  /// No description provided for @drawsFairnessNote.
  ///
  /// In en, this message translates to:
  /// **'Winners are picked at random by BarQody.'**
  String get drawsFairnessNote;

  /// No description provided for @drawsFreeEntry.
  ///
  /// In en, this message translates to:
  /// **'free entry'**
  String get drawsFreeEntry;

  /// No description provided for @drawsJoinFree.
  ///
  /// In en, this message translates to:
  /// **'Join free'**
  String get drawsJoinFree;

  /// No description provided for @drawsCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{business} · {joined} joined · {free}'**
  String drawsCardSubtitle(String business, int joined, String free);

  /// No description provided for @drawsJoinedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} joined'**
  String drawsJoinedCount(int count);

  /// No description provided for @drawsOpenUntilEnded.
  ///
  /// In en, this message translates to:
  /// **'Open until ended by business'**
  String get drawsOpenUntilEnded;

  /// No description provided for @drawsHasEnded.
  ///
  /// In en, this message translates to:
  /// **'This draw has ended'**
  String get drawsHasEnded;

  /// No description provided for @drawsDaysHoursLeft.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day} other{{days} days}} {hours} h left'**
  String drawsDaysHoursLeft(int days, int hours);

  /// No description provided for @drawsHoursMinutesLeft.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} m left'**
  String drawsHoursMinutesLeft(int hours, int minutes);

  /// No description provided for @drawsCountdownOpen.
  ///
  /// In en, this message translates to:
  /// **'OPEN'**
  String get drawsCountdownOpen;

  /// No description provided for @drawsCountdownEnded.
  ///
  /// In en, this message translates to:
  /// **'ENDED'**
  String get drawsCountdownEnded;

  /// No description provided for @drawsCountdownEndsInDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{ENDS IN 1 DAY} other{ENDS IN {days} DAYS}}'**
  String drawsCountdownEndsInDays(int days);

  /// No description provided for @drawsCountdownEndsInHm.
  ///
  /// In en, this message translates to:
  /// **'ENDS IN {hours}h {minutes}m'**
  String drawsCountdownEndsInHm(int hours, int minutes);

  /// No description provided for @drawsCountdownEndsSoon.
  ///
  /// In en, this message translates to:
  /// **'ENDS SOON'**
  String get drawsCountdownEndsSoon;

  /// No description provided for @drawsYoureIn.
  ///
  /// In en, this message translates to:
  /// **'You\'re in!'**
  String get drawsYoureIn;

  /// No description provided for @drawsGoToMyDraws.
  ///
  /// In en, this message translates to:
  /// **'Go to My Draws'**
  String get drawsGoToMyDraws;

  /// No description provided for @drawsJoinDraw.
  ///
  /// In en, this message translates to:
  /// **'Join draw'**
  String get drawsJoinDraw;

  /// No description provided for @drawsStepsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} step(s) left'**
  String drawsStepsLeft(int count);

  /// No description provided for @drawsProgressDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String drawsProgressDone(int done, int total);

  /// No description provided for @drawsCompleteMoreToJoin.
  ///
  /// In en, this message translates to:
  /// **'Complete {count} more to join'**
  String drawsCompleteMoreToJoin(int count);

  /// No description provided for @drawsVoteToEnter.
  ///
  /// In en, this message translates to:
  /// **'Vote to enter'**
  String get drawsVoteToEnter;

  /// No description provided for @drawsScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get drawsScan;

  /// No description provided for @drawsOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get drawsOpen;

  /// No description provided for @drawsInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get drawsInvite;

  /// No description provided for @drawsInviteFriendsBonus.
  ///
  /// In en, this message translates to:
  /// **'Invite friends for more chances'**
  String get drawsInviteFriendsBonus;

  /// No description provided for @drawsOptionalBonusHint.
  ///
  /// In en, this message translates to:
  /// **'Optional bonus steps can add extra entries.'**
  String get drawsOptionalBonusHint;

  /// No description provided for @drawsTicketResultDate.
  ///
  /// In en, this message translates to:
  /// **'{tickets} entries · result on {date}'**
  String drawsTicketResultDate(int tickets, String date);

  /// No description provided for @drawsCongratulations.
  ///
  /// In en, this message translates to:
  /// **'Congratulations!'**
  String get drawsCongratulations;

  /// No description provided for @drawsYouWonPrize.
  ///
  /// In en, this message translates to:
  /// **'You won {rank} prize'**
  String drawsYouWonPrize(String rank);

  /// No description provided for @drawsClaimBefore.
  ///
  /// In en, this message translates to:
  /// **'Claim before {date}'**
  String drawsClaimBefore(String date);

  /// No description provided for @drawsShowCodeAt.
  ///
  /// In en, this message translates to:
  /// **'Show this code at {business}'**
  String drawsShowCodeAt(String business);

  /// No description provided for @drawsShareMyWin.
  ///
  /// In en, this message translates to:
  /// **'Share my win'**
  String get drawsShareMyWin;

  /// No description provided for @drawsShareWinMessage.
  ///
  /// In en, this message translates to:
  /// **'I won {title} on BarQody!'**
  String drawsShareWinMessage(String title);

  /// No description provided for @drawsReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report this draw?'**
  String get drawsReportTitle;

  /// No description provided for @drawsReportBody.
  ///
  /// In en, this message translates to:
  /// **'BarQody may stop the draw if enough users report it.'**
  String get drawsReportBody;

  /// No description provided for @drawsReportSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Report submitted'**
  String get drawsReportSubmitted;

  /// No description provided for @drawsQuizDefault.
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get drawsQuizDefault;

  /// No description provided for @drawsQuizCompleted.
  ///
  /// In en, this message translates to:
  /// **'Quiz completed'**
  String get drawsQuizCompleted;

  /// No description provided for @drawsAnswerQuizToEnter.
  ///
  /// In en, this message translates to:
  /// **'Answer quiz to enter'**
  String get drawsAnswerQuizToEnter;

  /// No description provided for @drawsUploadPhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload your photo'**
  String get drawsUploadPhoto;

  /// No description provided for @drawsCastVote.
  ///
  /// In en, this message translates to:
  /// **'Cast your vote'**
  String get drawsCastVote;

  /// No description provided for @drawsWhoWillWin.
  ///
  /// In en, this message translates to:
  /// **'Who will win?'**
  String get drawsWhoWillWin;

  /// No description provided for @drawsHomeScore.
  ///
  /// In en, this message translates to:
  /// **'Home score'**
  String get drawsHomeScore;

  /// No description provided for @drawsAwayScore.
  ///
  /// In en, this message translates to:
  /// **'Away score'**
  String get drawsAwayScore;

  /// No description provided for @drawsSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get drawsSubmit;

  /// No description provided for @drawsOrderIdTitle.
  ///
  /// In en, this message translates to:
  /// **'Order id'**
  String get drawsOrderIdTitle;

  /// No description provided for @drawsOrderIdHint.
  ///
  /// In en, this message translates to:
  /// **'Paste order id from My Orders'**
  String get drawsOrderIdHint;

  /// No description provided for @drawsVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get drawsVerify;

  /// No description provided for @drawsEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter code'**
  String get drawsEnterCode;

  /// No description provided for @drawsJoinShareMessage.
  ///
  /// In en, this message translates to:
  /// **'Join my draw: {title}\n{url}'**
  String drawsJoinShareMessage(String title, String url);

  /// No description provided for @drawsYoureInToast.
  ///
  /// In en, this message translates to:
  /// **'You\'re in!'**
  String get drawsYoureInToast;

  /// No description provided for @drawsCouldNotJoin.
  ///
  /// In en, this message translates to:
  /// **'Could not join'**
  String get drawsCouldNotJoin;

  /// No description provided for @drawsCouldNotUpdate.
  ///
  /// In en, this message translates to:
  /// **'Could not update'**
  String get drawsCouldNotUpdate;

  /// No description provided for @drawsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Draws unavailable'**
  String get drawsUnavailable;

  /// No description provided for @drawsPeopleJoined.
  ///
  /// In en, this message translates to:
  /// **'People joined'**
  String get drawsPeopleJoined;

  /// No description provided for @drawsTotalEntries.
  ///
  /// In en, this message translates to:
  /// **'Total entries'**
  String get drawsTotalEntries;

  /// No description provided for @drawsNewFollowers.
  ///
  /// In en, this message translates to:
  /// **'New followers'**
  String get drawsNewFollowers;

  /// No description provided for @drawsShopVisits.
  ///
  /// In en, this message translates to:
  /// **'Shop visits'**
  String get drawsShopVisits;

  /// No description provided for @drawsRecentEntries.
  ///
  /// In en, this message translates to:
  /// **'Recent entries'**
  String get drawsRecentEntries;

  /// No description provided for @drawsPickWinners.
  ///
  /// In en, this message translates to:
  /// **'Pick winners'**
  String get drawsPickWinners;

  /// No description provided for @drawsPickWinnersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Random fair selection by BarQody'**
  String get drawsPickWinnersSubtitle;

  /// No description provided for @drawsEndEarly.
  ///
  /// In en, this message translates to:
  /// **'End early'**
  String get drawsEndEarly;

  /// No description provided for @drawsWinners.
  ///
  /// In en, this message translates to:
  /// **'Winners'**
  String get drawsWinners;

  /// No description provided for @drawsBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get drawsBackup;

  /// No description provided for @drawsMarkGiven.
  ///
  /// In en, this message translates to:
  /// **'Mark given'**
  String get drawsMarkGiven;

  /// No description provided for @drawsShareDraw.
  ///
  /// In en, this message translates to:
  /// **'Share draw'**
  String get drawsShareDraw;

  /// No description provided for @drawsDownloadPoster.
  ///
  /// In en, this message translates to:
  /// **'Download poster'**
  String get drawsDownloadPoster;

  /// No description provided for @drawsShareLink.
  ///
  /// In en, this message translates to:
  /// **'Share link'**
  String get drawsShareLink;

  /// No description provided for @drawsLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get drawsLinkCopied;

  /// No description provided for @drawsShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get drawsShare;

  /// No description provided for @drawsWinnersPicked.
  ///
  /// In en, this message translates to:
  /// **'Winners picked'**
  String get drawsWinnersPicked;

  /// No description provided for @drawsCouldNotPickWinners.
  ///
  /// In en, this message translates to:
  /// **'Could not pick winners'**
  String get drawsCouldNotPickWinners;

  /// No description provided for @drawsNoPhotoEntries.
  ///
  /// In en, this message translates to:
  /// **'No photo entries yet'**
  String get drawsNoPhotoEntries;

  /// No description provided for @drawsPickWinningPhotos.
  ///
  /// In en, this message translates to:
  /// **'Pick winning photos'**
  String get drawsPickWinningPhotos;

  /// No description provided for @drawsVotesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} votes'**
  String drawsVotesCount(int count);

  /// No description provided for @drawsWinningTeam.
  ///
  /// In en, this message translates to:
  /// **'Winning team'**
  String get drawsWinningTeam;

  /// No description provided for @drawsSubmitPredict.
  ///
  /// In en, this message translates to:
  /// **'Submit my pick'**
  String get drawsSubmitPredict;

  /// No description provided for @drawsVote.
  ///
  /// In en, this message translates to:
  /// **'Vote'**
  String get drawsVote;

  /// No description provided for @drawsNewDraw.
  ///
  /// In en, this message translates to:
  /// **'New draw'**
  String get drawsNewDraw;

  /// No description provided for @drawsExploreSection.
  ///
  /// In en, this message translates to:
  /// **'Draws near you'**
  String get drawsExploreSection;

  /// No description provided for @drawsProfileChip.
  ///
  /// In en, this message translates to:
  /// **'Draws'**
  String get drawsProfileChip;

  /// No description provided for @drawsActiveDrawsSheet.
  ///
  /// In en, this message translates to:
  /// **'Active draws'**
  String get drawsActiveDrawsSheet;

  /// No description provided for @drawsGrowToolNew.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get drawsGrowToolNew;

  /// No description provided for @drawsGrowToolTitle.
  ///
  /// In en, this message translates to:
  /// **'Draws'**
  String get drawsGrowToolTitle;

  /// No description provided for @drawsListWonClaim.
  ///
  /// In en, this message translates to:
  /// **'Won · claim {code}'**
  String drawsListWonClaim(String code);

  /// No description provided for @drawsListEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended · #{entry}'**
  String drawsListEnded(int entry);

  /// No description provided for @drawsListDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days} days left · #{entry}'**
  String drawsListDaysLeft(int days, int entry);

  /// No description provided for @drawsListEndsInHours.
  ///
  /// In en, this message translates to:
  /// **'Ends in {hours}h · #{entry}'**
  String drawsListEndsInHours(int hours, int entry);

  /// No description provided for @drawsListVoted.
  ///
  /// In en, this message translates to:
  /// **'Voted · #{entry}'**
  String drawsListVoted(int entry);

  /// No description provided for @drawsListPick.
  ///
  /// In en, this message translates to:
  /// **'Pick: {team} · #{entry}'**
  String drawsListPick(String team, int entry);

  /// No description provided for @drawsListDefault.
  ///
  /// In en, this message translates to:
  /// **'{business} · #{entry}'**
  String drawsListDefault(String business, String entry);

  /// No description provided for @drawsTypeSocialGiveaway.
  ///
  /// In en, this message translates to:
  /// **'Social giveaway'**
  String get drawsTypeSocialGiveaway;

  /// No description provided for @drawsTypeSocialGiveawaySub.
  ///
  /// In en, this message translates to:
  /// **'Follow and open social links'**
  String get drawsTypeSocialGiveawaySub;

  /// No description provided for @drawsTypeShopVisit.
  ///
  /// In en, this message translates to:
  /// **'Shop visit'**
  String get drawsTypeShopVisit;

  /// No description provided for @drawsTypeShopVisitSub.
  ///
  /// In en, this message translates to:
  /// **'Scan a QR at your shop'**
  String get drawsTypeShopVisitSub;

  /// No description provided for @drawsTypeBuyerDraw.
  ///
  /// In en, this message translates to:
  /// **'Buyer draw'**
  String get drawsTypeBuyerDraw;

  /// No description provided for @drawsTypeBuyerDrawSub.
  ///
  /// In en, this message translates to:
  /// **'Order, booking or bill code'**
  String get drawsTypeBuyerDrawSub;

  /// No description provided for @drawsTypeMatchPredict.
  ///
  /// In en, this message translates to:
  /// **'Match predict'**
  String get drawsTypeMatchPredict;

  /// No description provided for @drawsTypeMatchPredictSub.
  ///
  /// In en, this message translates to:
  /// **'Score and winner pick'**
  String get drawsTypeMatchPredictSub;

  /// No description provided for @drawsTypeQuiz.
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get drawsTypeQuiz;

  /// No description provided for @drawsTypeQuizSub.
  ///
  /// In en, this message translates to:
  /// **'Correct answers enter the draw'**
  String get drawsTypeQuizSub;

  /// No description provided for @drawsTypeVotePoll.
  ///
  /// In en, this message translates to:
  /// **'Vote / Poll'**
  String get drawsTypeVotePoll;

  /// No description provided for @drawsTypeVotePollSub.
  ///
  /// In en, this message translates to:
  /// **'Live results, optional draw'**
  String get drawsTypeVotePollSub;

  /// No description provided for @drawsTypePhotoContest.
  ///
  /// In en, this message translates to:
  /// **'Photo contest'**
  String get drawsTypePhotoContest;

  /// No description provided for @drawsTypePhotoContestSub.
  ///
  /// In en, this message translates to:
  /// **'Submissions and votes'**
  String get drawsTypePhotoContestSub;

  /// No description provided for @drawsTypeNamePicker.
  ///
  /// In en, this message translates to:
  /// **'Name picker'**
  String get drawsTypeNamePicker;

  /// No description provided for @drawsTypeNamePickerSub.
  ///
  /// In en, this message translates to:
  /// **'Paste comments, pick live'**
  String get drawsTypeNamePickerSub;

  /// No description provided for @drawsTypeFallback.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get drawsTypeFallback;

  /// No description provided for @drawsPrizeFirst.
  ///
  /// In en, this message translates to:
  /// **'1st prize'**
  String get drawsPrizeFirst;

  /// No description provided for @drawsPrizeNth.
  ///
  /// In en, this message translates to:
  /// **'{rank} prize'**
  String drawsPrizeNth(String rank);

  /// No description provided for @drawsHubEntriesDays.
  ///
  /// In en, this message translates to:
  /// **'{entries} entries · {time}'**
  String drawsHubEntriesDays(int entries, String time);

  /// No description provided for @drawsHubVotesDays.
  ///
  /// In en, this message translates to:
  /// **'{votes} votes · {time}'**
  String drawsHubVotesDays(int votes, String time);

  /// No description provided for @drawsHubDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days} days left'**
  String drawsHubDaysLeft(int days);

  /// No description provided for @drawsHubEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get drawsHubEnded;

  /// No description provided for @drawsReportAction.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get drawsReportAction;

  /// No description provided for @drawsOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get drawsOk;

  /// No description provided for @drawsTheBusiness.
  ///
  /// In en, this message translates to:
  /// **'the business'**
  String get drawsTheBusiness;

  /// No description provided for @drawsTba.
  ///
  /// In en, this message translates to:
  /// **'TBA'**
  String get drawsTba;

  /// No description provided for @drawsScanShopQr.
  ///
  /// In en, this message translates to:
  /// **'Scan shop QR'**
  String get drawsScanShopQr;

  /// No description provided for @drawsBusinessFallback.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get drawsBusinessFallback;

  /// No description provided for @drawsWinningTeamHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Pakistan'**
  String get drawsWinningTeamHint;

  /// No description provided for @drawsRecentEntryLine.
  ///
  /// In en, this message translates to:
  /// **'#{entry} · {tickets} entries'**
  String drawsRecentEntryLine(String entry, int tickets);

  /// No description provided for @drawsProfileChipWithCount.
  ///
  /// In en, this message translates to:
  /// **'Draws ({count})'**
  String drawsProfileChipWithCount(int count);

  /// No description provided for @drawsRulesPrizes.
  ///
  /// In en, this message translates to:
  /// **'Prizes'**
  String get drawsRulesPrizes;

  /// No description provided for @drawsRulesEntrySteps.
  ///
  /// In en, this message translates to:
  /// **'Entry steps'**
  String get drawsRulesEntrySteps;

  /// No description provided for @drawsRulesBonusPrefix.
  ///
  /// In en, this message translates to:
  /// **'Bonus: '**
  String get drawsRulesBonusPrefix;

  /// No description provided for @drawsPosterScanToJoin.
  ///
  /// In en, this message translates to:
  /// **'Scan to join'**
  String get drawsPosterScanToJoin;

  /// No description provided for @drawsPosterEndsLine.
  ///
  /// In en, this message translates to:
  /// **'{business} · ends {when}'**
  String drawsPosterEndsLine(String business, String when);

  /// No description provided for @drawsPosterEndsSoon.
  ///
  /// In en, this message translates to:
  /// **'soon'**
  String get drawsPosterEndsSoon;

  /// No description provided for @drawsPosterSaved.
  ///
  /// In en, this message translates to:
  /// **'Poster saved to gallery'**
  String get drawsPosterSaved;

  /// No description provided for @drawsPosterSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save poster'**
  String get drawsPosterSaveFailed;

  /// No description provided for @drawsPosterShareMessage.
  ///
  /// In en, this message translates to:
  /// **'Join: {title}\n{url}'**
  String drawsPosterShareMessage(String title, String url);

  /// No description provided for @drawsCreateStepChooseType.
  ///
  /// In en, this message translates to:
  /// **'Choose a type'**
  String get drawsCreateStepChooseType;

  /// No description provided for @drawsCreateStepPrizeDates.
  ///
  /// In en, this message translates to:
  /// **'Prize & dates'**
  String get drawsCreateStepPrizeDates;

  /// No description provided for @drawsCreateStepConditions.
  ///
  /// In en, this message translates to:
  /// **'Conditions'**
  String get drawsCreateStepConditions;

  /// No description provided for @drawsCreateStepPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get drawsCreateStepPreview;

  /// No description provided for @drawsCreateStepProgress.
  ///
  /// In en, this message translates to:
  /// **'{label} · {current}/{total}'**
  String drawsCreateStepProgress(String label, int current, int total);

  /// No description provided for @drawsCreateAddTitleToast.
  ///
  /// In en, this message translates to:
  /// **'Add a draw title'**
  String get drawsCreateAddTitleToast;

  /// No description provided for @drawsCreateCouldNotSave.
  ///
  /// In en, this message translates to:
  /// **'Could not save draw'**
  String get drawsCreateCouldNotSave;

  /// No description provided for @drawsCreateDrawTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Draw title'**
  String get drawsCreateDrawTitleLabel;

  /// No description provided for @drawsCreateChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get drawsCreateChangePhoto;

  /// No description provided for @drawsCreatePhotoSelected.
  ///
  /// In en, this message translates to:
  /// **'Photo selected'**
  String get drawsCreatePhotoSelected;

  /// No description provided for @drawsCreatePrizeSecondOptional.
  ///
  /// In en, this message translates to:
  /// **'2nd prize (optional)'**
  String get drawsCreatePrizeSecondOptional;

  /// No description provided for @drawsCreatePrizeThirdOptional.
  ///
  /// In en, this message translates to:
  /// **'3rd prize (optional)'**
  String get drawsCreatePrizeThirdOptional;

  /// No description provided for @drawsCreateStarts.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get drawsCreateStarts;

  /// No description provided for @drawsCreateEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get drawsCreateEnds;

  /// No description provided for @drawsCreateWinnersCount.
  ///
  /// In en, this message translates to:
  /// **'Winners'**
  String get drawsCreateWinnersCount;

  /// No description provided for @drawsCreateMaxEntries.
  ///
  /// In en, this message translates to:
  /// **'Max entries (0 = no limit)'**
  String get drawsCreateMaxEntries;

  /// No description provided for @drawsCreateToEnterRequired.
  ///
  /// In en, this message translates to:
  /// **'To enter (required)'**
  String get drawsCreateToEnterRequired;

  /// No description provided for @drawsCreateRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get drawsCreateRequired;

  /// No description provided for @drawsCreateBonusSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Bonus +{bonus} (max {max})'**
  String drawsCreateBonusSubtitle(int bonus, int max);

  /// No description provided for @drawsCreateWhoCanJoin.
  ///
  /// In en, this message translates to:
  /// **'Who can join'**
  String get drawsCreateWhoCanJoin;

  /// No description provided for @drawsCreateAudienceEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get drawsCreateAudienceEveryone;

  /// No description provided for @drawsCreateAudienceFollowers.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get drawsCreateAudienceFollowers;

  /// No description provided for @drawsCreateAudienceNewCustomers.
  ///
  /// In en, this message translates to:
  /// **'New customers'**
  String get drawsCreateAudienceNewCustomers;

  /// No description provided for @drawsCreateAudienceCity.
  ///
  /// In en, this message translates to:
  /// **'One city only'**
  String get drawsCreateAudienceCity;

  /// No description provided for @drawsCreateCityName.
  ///
  /// In en, this message translates to:
  /// **'City name'**
  String get drawsCreateCityName;

  /// No description provided for @drawsCreateAddEntryStep.
  ///
  /// In en, this message translates to:
  /// **'Add entry step'**
  String get drawsCreateAddEntryStep;

  /// No description provided for @drawsCreateFairnessAfterClose.
  ///
  /// In en, this message translates to:
  /// **'Winners are picked at random by BarQody after entries close.'**
  String get drawsCreateFairnessAfterClose;

  /// No description provided for @drawsCreateLockAfterFirstEntry.
  ///
  /// In en, this message translates to:
  /// **'After the first entry, prizes and conditions cannot be changed.'**
  String get drawsCreateLockAfterFirstEntry;

  /// No description provided for @drawsCreateSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save as draft'**
  String get drawsCreateSaveDraft;

  /// No description provided for @drawsCreatePublishDraw.
  ///
  /// In en, this message translates to:
  /// **'Publish draw'**
  String get drawsCreatePublishDraw;

  /// No description provided for @drawsCreateQuizQuestion.
  ///
  /// In en, this message translates to:
  /// **'Quiz question'**
  String get drawsCreateQuizQuestion;

  /// No description provided for @drawsCreateCorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct answer'**
  String get drawsCreateCorrectAnswer;

  /// No description provided for @drawsCreateMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Match title'**
  String get drawsCreateMatchTitle;

  /// No description provided for @drawsCreateTeam1.
  ///
  /// In en, this message translates to:
  /// **'Team 1'**
  String get drawsCreateTeam1;

  /// No description provided for @drawsCreateTeam2.
  ///
  /// In en, this message translates to:
  /// **'Team 2'**
  String get drawsCreateTeam2;

  /// No description provided for @drawsCreatePollQuestion.
  ///
  /// In en, this message translates to:
  /// **'Poll question'**
  String get drawsCreatePollQuestion;

  /// No description provided for @drawsCreateOption1.
  ///
  /// In en, this message translates to:
  /// **'Option 1'**
  String get drawsCreateOption1;

  /// No description provided for @drawsCreateOption2.
  ///
  /// In en, this message translates to:
  /// **'Option 2'**
  String get drawsCreateOption2;

  /// No description provided for @drawsCreateOption3.
  ///
  /// In en, this message translates to:
  /// **'Option 3'**
  String get drawsCreateOption3;

  /// No description provided for @drawsCreateNumberOfWinners.
  ///
  /// In en, this message translates to:
  /// **'Number of winners'**
  String get drawsCreateNumberOfWinners;

  /// No description provided for @drawsCreateMinimumBill.
  ///
  /// In en, this message translates to:
  /// **'Minimum bill amount'**
  String get drawsCreateMinimumBill;

  /// No description provided for @drawsCreateAllowPurchase.
  ///
  /// In en, this message translates to:
  /// **'Allow purchase condition'**
  String get drawsCreateAllowPurchase;

  /// No description provided for @drawsCreateAllowPurchaseHint.
  ///
  /// In en, this message translates to:
  /// **'Off in regions where purchase entry is not legal'**
  String get drawsCreateAllowPurchaseHint;

  /// No description provided for @drawsConditionStepType.
  ///
  /// In en, this message translates to:
  /// **'Step type'**
  String get drawsConditionStepType;

  /// No description provided for @drawsConditionLabel.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get drawsConditionLabel;

  /// No description provided for @drawsConditionDetail.
  ///
  /// In en, this message translates to:
  /// **'Detail / URL / hint'**
  String get drawsConditionDetail;

  /// No description provided for @drawsConditionSecretCode.
  ///
  /// In en, this message translates to:
  /// **'Secret code'**
  String get drawsConditionSecretCode;

  /// No description provided for @drawsConditionRequiredToEnter.
  ///
  /// In en, this message translates to:
  /// **'Required to enter'**
  String get drawsConditionRequiredToEnter;

  /// No description provided for @drawsConditionBonusPerCompletion.
  ///
  /// In en, this message translates to:
  /// **'Bonus entries per completion'**
  String get drawsConditionBonusPerCompletion;

  /// No description provided for @drawsConditionMaxBonus.
  ///
  /// In en, this message translates to:
  /// **'Max bonus completions'**
  String get drawsConditionMaxBonus;

  /// No description provided for @drawsConditionSaveStep.
  ///
  /// In en, this message translates to:
  /// **'Save step'**
  String get drawsConditionSaveStep;

  /// No description provided for @drawsConditionKindFollowBarqody.
  ///
  /// In en, this message translates to:
  /// **'Follow on BarQody'**
  String get drawsConditionKindFollowBarqody;

  /// No description provided for @drawsConditionKindOpenInstagram.
  ///
  /// In en, this message translates to:
  /// **'Open Instagram'**
  String get drawsConditionKindOpenInstagram;

  /// No description provided for @drawsConditionKindOpenTiktok.
  ///
  /// In en, this message translates to:
  /// **'Open TikTok'**
  String get drawsConditionKindOpenTiktok;

  /// No description provided for @drawsConditionKindOpenFacebook.
  ///
  /// In en, this message translates to:
  /// **'Open Facebook'**
  String get drawsConditionKindOpenFacebook;

  /// No description provided for @drawsConditionKindOpenYoutube.
  ///
  /// In en, this message translates to:
  /// **'Open YouTube'**
  String get drawsConditionKindOpenYoutube;

  /// No description provided for @drawsConditionKindQrScan.
  ///
  /// In en, this message translates to:
  /// **'Scan QR at shop'**
  String get drawsConditionKindQrScan;

  /// No description provided for @drawsConditionKindSecretCode.
  ///
  /// In en, this message translates to:
  /// **'Secret code'**
  String get drawsConditionKindSecretCode;

  /// No description provided for @drawsConditionKindOrderBooking.
  ///
  /// In en, this message translates to:
  /// **'Order or booking'**
  String get drawsConditionKindOrderBooking;

  /// No description provided for @drawsConditionKindMinimumBill.
  ///
  /// In en, this message translates to:
  /// **'Minimum bill'**
  String get drawsConditionKindMinimumBill;

  /// No description provided for @drawsConditionKindStampCard.
  ///
  /// In en, this message translates to:
  /// **'Stamp card'**
  String get drawsConditionKindStampCard;

  /// No description provided for @drawsConditionKindInviteFriend.
  ///
  /// In en, this message translates to:
  /// **'Invite a friend'**
  String get drawsConditionKindInviteFriend;

  /// No description provided for @drawsNamePickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Name picker'**
  String get drawsNamePickerTitle;

  /// No description provided for @drawsNamePickerPasteHint.
  ///
  /// In en, this message translates to:
  /// **'Paste names or comments, one per line'**
  String get drawsNamePickerPasteHint;

  /// No description provided for @drawsNamePickerPickWinner.
  ///
  /// In en, this message translates to:
  /// **'Pick winner'**
  String get drawsNamePickerPickWinner;

  /// No description provided for @drawsNamePickerPicking.
  ///
  /// In en, this message translates to:
  /// **'Picking…'**
  String get drawsNamePickerPicking;

  /// No description provided for @drawsNamePickerMinNames.
  ///
  /// In en, this message translates to:
  /// **'Add at least two names'**
  String get drawsNamePickerMinNames;

  /// No description provided for @adminConsoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin console'**
  String get adminConsoleTitle;

  /// No description provided for @adminConsoleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review reported draws'**
  String get adminConsoleSubtitle;

  /// No description provided for @adminLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin sign in'**
  String get adminLoginTitle;

  /// No description provided for @adminEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get adminEmail;

  /// No description provided for @adminPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get adminPassword;

  /// No description provided for @adminSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get adminSignIn;

  /// No description provided for @adminSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get adminSignOut;

  /// No description provided for @adminReportedDrawsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reported draws'**
  String get adminReportedDrawsTitle;

  /// No description provided for @adminNoReportedDraws.
  ///
  /// In en, this message translates to:
  /// **'No reported draws'**
  String get adminNoReportedDraws;

  /// No description provided for @adminReports.
  ///
  /// In en, this message translates to:
  /// **'{count} reports'**
  String adminReports(int count);

  /// No description provided for @adminStoppedBadge.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get adminStoppedBadge;

  /// No description provided for @adminStopDraw.
  ///
  /// In en, this message translates to:
  /// **'Stop draw'**
  String get adminStopDraw;

  /// No description provided for @adminClearReports.
  ///
  /// In en, this message translates to:
  /// **'Clear reports'**
  String get adminClearReports;

  /// No description provided for @adminDrawStopped.
  ///
  /// In en, this message translates to:
  /// **'Draw stopped'**
  String get adminDrawStopped;

  /// No description provided for @adminReportsCleared.
  ///
  /// In en, this message translates to:
  /// **'Reports cleared'**
  String get adminReportsCleared;

  /// No description provided for @adminLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign in failed'**
  String get adminLoginFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'af',
    'ar',
    'az',
    'be',
    'bg',
    'bn',
    'ca',
    'cs',
    'da',
    'de',
    'el',
    'en',
    'es',
    'et',
    'fa',
    'fi',
    'fil',
    'fr',
    'ga',
    'gu',
    'ha',
    'he',
    'hi',
    'hr',
    'hu',
    'id',
    'it',
    'ja',
    'ka',
    'kk',
    'kn',
    'ko',
    'ky',
    'lo',
    'lt',
    'lv',
    'mk',
    'ml',
    'mr',
    'ms',
    'nb',
    'nl',
    'pa',
    'pl',
    'ps',
    'pt',
    'ro',
    'ru',
    'rw',
    'si',
    'sk',
    'sl',
    'sq',
    'sr',
    'sv',
    'sw',
    'ta',
    'te',
    'th',
    'tr',
    'uk',
    'ur',
    'uz',
    'vi',
    'zh',
    'zu',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'be':
      {
        switch (locale.countryCode) {
          case 'BY':
            return AppLocalizationsBeBy();
        }
        break;
      }
    case 'ky':
      {
        switch (locale.countryCode) {
          case 'KG':
            return AppLocalizationsKyKg();
        }
        break;
      }
    case 'ps':
      {
        switch (locale.countryCode) {
          case 'AF':
            return AppLocalizationsPsAf();
        }
        break;
      }
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'BR':
            return AppLocalizationsPtBr();
          case 'PT':
            return AppLocalizationsPtPt();
        }
        break;
      }
    case 'rw':
      {
        switch (locale.countryCode) {
          case 'RW':
            return AppLocalizationsRwRw();
        }
        break;
      }
    case 'si':
      {
        switch (locale.countryCode) {
          case 'LK':
            return AppLocalizationsSiLk();
        }
        break;
      }
    case 'zh':
      {
        switch (locale.countryCode) {
          case 'CN':
            return AppLocalizationsZhCn();
          case 'HK':
            return AppLocalizationsZhHk();
          case 'TW':
            return AppLocalizationsZhTw();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'af':
      return AppLocalizationsAf();
    case 'ar':
      return AppLocalizationsAr();
    case 'az':
      return AppLocalizationsAz();
    case 'be':
      return AppLocalizationsBe();
    case 'bg':
      return AppLocalizationsBg();
    case 'bn':
      return AppLocalizationsBn();
    case 'ca':
      return AppLocalizationsCa();
    case 'cs':
      return AppLocalizationsCs();
    case 'da':
      return AppLocalizationsDa();
    case 'de':
      return AppLocalizationsDe();
    case 'el':
      return AppLocalizationsEl();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'et':
      return AppLocalizationsEt();
    case 'fa':
      return AppLocalizationsFa();
    case 'fi':
      return AppLocalizationsFi();
    case 'fil':
      return AppLocalizationsFil();
    case 'fr':
      return AppLocalizationsFr();
    case 'ga':
      return AppLocalizationsGa();
    case 'gu':
      return AppLocalizationsGu();
    case 'ha':
      return AppLocalizationsHa();
    case 'he':
      return AppLocalizationsHe();
    case 'hi':
      return AppLocalizationsHi();
    case 'hr':
      return AppLocalizationsHr();
    case 'hu':
      return AppLocalizationsHu();
    case 'id':
      return AppLocalizationsId();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ka':
      return AppLocalizationsKa();
    case 'kk':
      return AppLocalizationsKk();
    case 'kn':
      return AppLocalizationsKn();
    case 'ko':
      return AppLocalizationsKo();
    case 'ky':
      return AppLocalizationsKy();
    case 'lo':
      return AppLocalizationsLo();
    case 'lt':
      return AppLocalizationsLt();
    case 'lv':
      return AppLocalizationsLv();
    case 'mk':
      return AppLocalizationsMk();
    case 'ml':
      return AppLocalizationsMl();
    case 'mr':
      return AppLocalizationsMr();
    case 'ms':
      return AppLocalizationsMs();
    case 'nb':
      return AppLocalizationsNb();
    case 'nl':
      return AppLocalizationsNl();
    case 'pa':
      return AppLocalizationsPa();
    case 'pl':
      return AppLocalizationsPl();
    case 'ps':
      return AppLocalizationsPs();
    case 'pt':
      return AppLocalizationsPt();
    case 'ro':
      return AppLocalizationsRo();
    case 'ru':
      return AppLocalizationsRu();
    case 'rw':
      return AppLocalizationsRw();
    case 'si':
      return AppLocalizationsSi();
    case 'sk':
      return AppLocalizationsSk();
    case 'sl':
      return AppLocalizationsSl();
    case 'sq':
      return AppLocalizationsSq();
    case 'sr':
      return AppLocalizationsSr();
    case 'sv':
      return AppLocalizationsSv();
    case 'sw':
      return AppLocalizationsSw();
    case 'ta':
      return AppLocalizationsTa();
    case 'te':
      return AppLocalizationsTe();
    case 'th':
      return AppLocalizationsTh();
    case 'tr':
      return AppLocalizationsTr();
    case 'uk':
      return AppLocalizationsUk();
    case 'ur':
      return AppLocalizationsUr();
    case 'uz':
      return AppLocalizationsUz();
    case 'vi':
      return AppLocalizationsVi();
    case 'zh':
      return AppLocalizationsZh();
    case 'zu':
      return AppLocalizationsZu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
