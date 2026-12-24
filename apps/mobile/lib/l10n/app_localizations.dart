import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitleIncidents.
  ///
  /// In en, this message translates to:
  /// **'Müru · Incidents'**
  String get appTitleIncidents;

  /// No description provided for @antiDiagnosisCopy.
  ///
  /// In en, this message translates to:
  /// **'Records only — Müru never diagnoses or changes treatments.'**
  String get antiDiagnosisCopy;

  /// No description provided for @incidentKindVomit.
  ///
  /// In en, this message translates to:
  /// **'Vomit'**
  String get incidentKindVomit;

  /// No description provided for @incidentKindDiarrhea.
  ///
  /// In en, this message translates to:
  /// **'Diarrhea'**
  String get incidentKindDiarrhea;

  /// No description provided for @incidentKindDidNotEat.
  ///
  /// In en, this message translates to:
  /// **'Did not eat'**
  String get incidentKindDidNotEat;

  /// No description provided for @incidentKindCough.
  ///
  /// In en, this message translates to:
  /// **'Cough'**
  String get incidentKindCough;

  /// No description provided for @incidentKindLethargy.
  ///
  /// In en, this message translates to:
  /// **'Lethargy'**
  String get incidentKindLethargy;

  /// No description provided for @incidentKindOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get incidentKindOther;

  /// No description provided for @incidentSeverityMild.
  ///
  /// In en, this message translates to:
  /// **'Mild'**
  String get incidentSeverityMild;

  /// No description provided for @incidentSeverityModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get incidentSeverityModerate;

  /// No description provided for @incidentSeveritySevere.
  ///
  /// In en, this message translates to:
  /// **'Severe'**
  String get incidentSeveritySevere;

  /// No description provided for @moreInfo.
  ///
  /// In en, this message translates to:
  /// **'More information'**
  String get moreInfo;

  /// No description provided for @alsoSaveToSalud.
  ///
  /// In en, this message translates to:
  /// **'Also save to Salud'**
  String get alsoSaveToSalud;

  /// No description provided for @quickSave.
  ///
  /// In en, this message translates to:
  /// **'Quick save'**
  String get quickSave;

  /// No description provided for @feedingDidNotEatPrompt.
  ///
  /// In en, this message translates to:
  /// **'Also log as an incident?'**
  String get feedingDidNotEatPrompt;

  /// No description provided for @promptAccept.
  ///
  /// In en, this message translates to:
  /// **'Yes, log incident'**
  String get promptAccept;

  /// No description provided for @promptDecline.
  ///
  /// In en, this message translates to:
  /// **'No thanks'**
  String get promptDecline;

  /// No description provided for @openActivePet.
  ///
  /// In en, this message translates to:
  /// **'Open active pet'**
  String get openActivePet;

  /// No description provided for @openArchivedPet.
  ///
  /// In en, this message translates to:
  /// **'Open archived pet'**
  String get openArchivedPet;

  /// No description provided for @durationMinutesLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration minutes'**
  String get durationMinutesLabel;

  /// No description provided for @durationTextLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration text'**
  String get durationTextLabel;

  /// No description provided for @otherNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Other note'**
  String get otherNoteLabel;

  /// No description provided for @markDidNotEat.
  ///
  /// In en, this message translates to:
  /// **'Mark did not eat'**
  String get markDidNotEat;

  /// No description provided for @needOtherNote.
  ///
  /// In en, this message translates to:
  /// **'Other requires a note'**
  String get needOtherNote;

  /// No description provided for @attachPhotoMeta.
  ///
  /// In en, this message translates to:
  /// **'Attach photo metadata'**
  String get attachPhotoMeta;

  /// No description provided for @appTitleCareTasks.
  ///
  /// In en, this message translates to:
  /// **'Müru · Care tasks'**
  String get appTitleCareTasks;

  /// No description provided for @completeCareTask.
  ///
  /// In en, this message translates to:
  /// **'Complete care task'**
  String get completeCareTask;

  /// No description provided for @appTitleHistory.
  ///
  /// In en, this message translates to:
  /// **'Müru · History'**
  String get appTitleHistory;

  /// No description provided for @historyClinicalFilter.
  ///
  /// In en, this message translates to:
  /// **'Clinical filter'**
  String get historyClinicalFilter;

  /// No description provided for @historyShortcutWeight.
  ///
  /// In en, this message translates to:
  /// **'Open weight'**
  String get historyShortcutWeight;

  /// No description provided for @historyShortcutLabs.
  ///
  /// In en, this message translates to:
  /// **'Open labs'**
  String get historyShortcutLabs;

  /// No description provided for @historyEntryCount.
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get historyEntryCount;

  /// No description provided for @appTitleExpenses.
  ///
  /// In en, this message translates to:
  /// **'Müru · Expenses'**
  String get appTitleExpenses;

  /// No description provided for @openHousehold.
  ///
  /// In en, this message translates to:
  /// **'Open household'**
  String get openHousehold;

  /// No description provided for @setHouseholdCurrency.
  ///
  /// In en, this message translates to:
  /// **'Set household currency'**
  String get setHouseholdCurrency;

  /// No description provided for @saveExpense.
  ///
  /// In en, this message translates to:
  /// **'Save shared expense'**
  String get saveExpense;

  /// No description provided for @appTitleServices.
  ///
  /// In en, this message translates to:
  /// **'Müru · Services'**
  String get appTitleServices;

  /// No description provided for @servicesNoMarketplaceCopy.
  ///
  /// In en, this message translates to:
  /// **'Contacts and appointments only — no in-app booking.'**
  String get servicesNoMarketplaceCopy;

  /// No description provided for @saveServiceContact.
  ///
  /// In en, this message translates to:
  /// **'Save contact'**
  String get saveServiceContact;

  /// No description provided for @openBookingUrl.
  ///
  /// In en, this message translates to:
  /// **'Open booking URL'**
  String get openBookingUrl;

  /// No description provided for @saveServiceAppointment.
  ///
  /// In en, this message translates to:
  /// **'Save appointment'**
  String get saveServiceAppointment;

  /// No description provided for @attemptInAppBooking.
  ///
  /// In en, this message translates to:
  /// **'Attempt in-app booking'**
  String get attemptInAppBooking;

  /// No description provided for @appTitleRoot.
  ///
  /// In en, this message translates to:
  /// **'Müru'**
  String get appTitleRoot;

  /// No description provided for @appTitlePrimerProducto.
  ///
  /// In en, this message translates to:
  /// **'Müru · Primer producto'**
  String get appTitlePrimerProducto;

  /// No description provided for @appTitleSaludCompleta.
  ///
  /// In en, this message translates to:
  /// **'Müru · Salud completa'**
  String get appTitleSaludCompleta;

  /// No description provided for @appTitleSoftGate.
  ///
  /// In en, this message translates to:
  /// **'Feature soft-gate'**
  String get appTitleSoftGate;

  /// No description provided for @handoffEmptyPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Empty state — nothing to show yet.'**
  String get handoffEmptyPlaceholder;

  /// No description provided for @handoffErrorPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Error state — the action could not be completed.'**
  String get handoffErrorPlaceholder;

  /// No description provided for @appTitleDocumentsBackup.
  ///
  /// In en, this message translates to:
  /// **'Müru · Documents'**
  String get appTitleDocumentsBackup;

  /// No description provided for @appTitleSettings.
  ///
  /// In en, this message translates to:
  /// **'Müru · Settings'**
  String get appTitleSettings;

  /// No description provided for @osBackupGuidance.
  ///
  /// In en, this message translates to:
  /// **'Household files live in Müru and show on every device. Files are encrypted. Turn on iCloud or Google backup so this phone keeps an extra copy.'**
  String get osBackupGuidance;

  /// No description provided for @exportCareWarning.
  ///
  /// In en, this message translates to:
  /// **'Only share the ZIP with people you trust.'**
  String get exportCareWarning;

  /// No description provided for @exportHousehold.
  ///
  /// In en, this message translates to:
  /// **'Export all household documents'**
  String get exportHousehold;

  /// No description provided for @exportPet.
  ///
  /// In en, this message translates to:
  /// **'Export this pet'**
  String get exportPet;

  /// No description provided for @exportEmpty.
  ///
  /// In en, this message translates to:
  /// **'No documents to export'**
  String get exportEmpty;

  /// No description provided for @exportError.
  ///
  /// In en, this message translates to:
  /// **'Could not export documents'**
  String get exportError;

  /// No description provided for @exportRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get exportRetry;

  /// No description provided for @exportWarnSkipped.
  ///
  /// In en, this message translates to:
  /// **'Some files were missing and skipped'**
  String get exportWarnSkipped;

  /// No description provided for @exportShared.
  ///
  /// In en, this message translates to:
  /// **'Share sheet opened'**
  String get exportShared;

  /// No description provided for @exportCancelled.
  ///
  /// In en, this message translates to:
  /// **'Share cancelled'**
  String get exportCancelled;

  /// No description provided for @openDocumentsBackup.
  ///
  /// In en, this message translates to:
  /// **'Documents & backup'**
  String get openDocumentsBackup;

  /// No description provided for @settingsBackupSection.
  ///
  /// In en, this message translates to:
  /// **'Backup & export'**
  String get settingsBackupSection;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
