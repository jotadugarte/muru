// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitleIncidents => 'Müru · Incidencias';

  @override
  String get antiDiagnosisCopy =>
      'Solo registros — Müru nunca diagnostica ni cambia tratamientos.';

  @override
  String get incidentKindVomit => 'Vómito';

  @override
  String get incidentKindDiarrhea => 'Diarrea';

  @override
  String get incidentKindDidNotEat => 'No comió';

  @override
  String get incidentKindCough => 'Tos';

  @override
  String get incidentKindLethargy => 'Letargo';

  @override
  String get incidentKindOther => 'Otro';

  @override
  String get incidentSeverityMild => 'Leve';

  @override
  String get incidentSeverityModerate => 'Moderado';

  @override
  String get incidentSeveritySevere => 'Severo';

  @override
  String get moreInfo => 'Más información';

  @override
  String get alsoSaveToSalud => 'También en Salud';

  @override
  String get quickSave => 'Guardar rápido';

  @override
  String get feedingDidNotEatPrompt => '¿Anotar también como incidencia?';

  @override
  String get promptAccept => 'Sí, anotar incidencia';

  @override
  String get promptDecline => 'No, gracias';

  @override
  String get openActivePet => 'Abrir mascota activa';

  @override
  String get openArchivedPet => 'Abrir mascota archivada';

  @override
  String get durationMinutesLabel => 'Duración (minutos)';

  @override
  String get durationTextLabel => 'Duración (texto)';

  @override
  String get otherNoteLabel => 'Nota para otro';

  @override
  String get markDidNotEat => 'Marcar no comió';

  @override
  String get needOtherNote => 'Otro requiere una nota';

  @override
  String get attachPhotoMeta => 'Adjuntar metadatos de foto';
}
