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
}
