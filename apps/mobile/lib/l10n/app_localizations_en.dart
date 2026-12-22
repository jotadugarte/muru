// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitleIncidents => 'Müru · Incidents';

  @override
  String get antiDiagnosisCopy =>
      'Records only — Müru never diagnoses or changes treatments.';

  @override
  String get incidentKindVomit => 'Vomit';

  @override
  String get incidentKindDiarrhea => 'Diarrhea';

  @override
  String get incidentKindDidNotEat => 'Did not eat';

  @override
  String get incidentKindCough => 'Cough';

  @override
  String get incidentKindLethargy => 'Lethargy';

  @override
  String get incidentKindOther => 'Other';

  @override
  String get incidentSeverityMild => 'Mild';

  @override
  String get incidentSeverityModerate => 'Moderate';

  @override
  String get incidentSeveritySevere => 'Severe';

  @override
  String get moreInfo => 'More information';

  @override
  String get alsoSaveToSalud => 'Also save to Salud';

  @override
  String get quickSave => 'Quick save';

  @override
  String get feedingDidNotEatPrompt => 'Also log as an incident?';

  @override
  String get promptAccept => 'Yes, log incident';

  @override
  String get promptDecline => 'No thanks';

  @override
  String get openActivePet => 'Open active pet';

  @override
  String get openArchivedPet => 'Open archived pet';

  @override
  String get durationMinutesLabel => 'Duration minutes';

  @override
  String get durationTextLabel => 'Duration text';

  @override
  String get otherNoteLabel => 'Other note';

  @override
  String get markDidNotEat => 'Mark did not eat';

  @override
  String get needOtherNote => 'Other requires a note';

  @override
  String get attachPhotoMeta => 'Attach photo metadata';

  @override
  String get appTitleCareTasks => 'Müru · Care tasks';

  @override
  String get completeCareTask => 'Complete care task';

  @override
  String get appTitleHistory => 'Müru · History';

  @override
  String get historyClinicalFilter => 'Clinical filter';

  @override
  String get historyShortcutWeight => 'Open weight';

  @override
  String get historyShortcutLabs => 'Open labs';

  @override
  String get historyEntryCount => 'Entries';

  @override
  String get appTitleExpenses => 'Müru · Expenses';

  @override
  String get openHousehold => 'Open household';

  @override
  String get setHouseholdCurrency => 'Set household currency';

  @override
  String get saveExpense => 'Save shared expense';

  @override
  String get appTitleServices => 'Müru · Services';

  @override
  String get servicesNoMarketplaceCopy =>
      'Contacts and appointments only — no in-app booking.';

  @override
  String get saveServiceContact => 'Save contact';

  @override
  String get openBookingUrl => 'Open booking URL';

  @override
  String get saveServiceAppointment => 'Save appointment';

  @override
  String get attemptInAppBooking => 'Attempt in-app booking';

  @override
  String get appTitleRoot => 'Müru';

  @override
  String get appTitlePrimerProducto => 'Müru · Primer producto';

  @override
  String get appTitleSaludCompleta => 'Müru · Salud completa';

  @override
  String get appTitleSoftGate => 'Feature soft-gate';

  @override
  String get handoffEmptyPlaceholder => 'Empty state — nothing to show yet.';

  @override
  String get handoffErrorPlaceholder =>
      'Error state — the action could not be completed.';

  @override
  String get appTitleDocumentsBackup => 'Müru · Documents';

  @override
  String get appTitleSettings => 'Müru · Settings';

  @override
  String get osBackupGuidance =>
      'Household files live in Müru and show on every device. Files are encrypted. Turn on iCloud or Google backup so this phone keeps an extra copy.';

  @override
  String get exportCareWarning => 'Only share the ZIP with people you trust.';

  @override
  String get exportHousehold => 'Export all household documents';

  @override
  String get exportPet => 'Export this pet';

  @override
  String get exportEmpty => 'No documents to export';

  @override
  String get exportError => 'Could not export documents';

  @override
  String get exportRetry => 'Retry';

  @override
  String get exportWarnSkipped => 'Some files were missing and skipped';

  @override
  String get exportShared => 'Share sheet opened';

  @override
  String get exportCancelled => 'Share cancelled';

  @override
  String get openDocumentsBackup => 'Documents & backup';

  @override
  String get settingsBackupSection => 'Backup & export';
}
