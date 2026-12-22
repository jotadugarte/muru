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

  @override
  String get appTitleCareTasks => 'Müru · Tareas de cuidado';

  @override
  String get completeCareTask => 'Completar tarea';

  @override
  String get appTitleHistory => 'Müru · Historial';

  @override
  String get historyClinicalFilter => 'Filtro clínico';

  @override
  String get historyShortcutWeight => 'Abrir peso';

  @override
  String get historyShortcutLabs => 'Abrir labs';

  @override
  String get historyEntryCount => 'Entradas';

  @override
  String get appTitleExpenses => 'Müru · Gastos';

  @override
  String get openHousehold => 'Abrir hogar';

  @override
  String get setHouseholdCurrency => 'Definir moneda del hogar';

  @override
  String get saveExpense => 'Guardar gasto compartido';

  @override
  String get appTitleServices => 'Müru · Servicios';

  @override
  String get servicesNoMarketplaceCopy =>
      'Solo contactos y citas — sin reservas en la app.';

  @override
  String get saveServiceContact => 'Guardar contacto';

  @override
  String get openBookingUrl => 'Abrir URL de reserva';

  @override
  String get saveServiceAppointment => 'Guardar cita';

  @override
  String get attemptInAppBooking => 'Intentar reserva en la app';

  @override
  String get appTitleRoot => 'Müru';

  @override
  String get appTitlePrimerProducto => 'Müru · Primer producto';

  @override
  String get appTitleSaludCompleta => 'Müru · Salud completa';

  @override
  String get appTitleSoftGate => 'Feature soft-gate';

  @override
  String get handoffEmptyPlaceholder =>
      'Estado vacío — aún no hay datos para mostrar.';

  @override
  String get handoffErrorPlaceholder =>
      'Estado de error — no se pudo completar la acción.';

  @override
  String get appTitleDocumentsBackup => 'Müru · Documentos';

  @override
  String get appTitleSettings => 'Müru · Ajustes';

  @override
  String get osBackupGuidance =>
      'Los archivos del hogar viven en Müru y se ven en cada dispositivo. Los archivos están cifrados. Activa el respaldo de iCloud o Google para que este teléfono conserve una copia extra.';

  @override
  String get exportCareWarning => 'Comparte el ZIP solo con quien confíes.';

  @override
  String get exportHousehold => 'Exportar todos los documentos del hogar';

  @override
  String get exportPet => 'Exportar esta mascota';

  @override
  String get exportEmpty => 'No hay documentos para exportar';

  @override
  String get exportError => 'No se pudieron exportar los documentos';

  @override
  String get exportRetry => 'Reintentar';

  @override
  String get exportWarnSkipped => 'Algunos archivos faltaban y se omitieron';

  @override
  String get exportShared => 'Hoja de compartir abierta';

  @override
  String get exportCancelled => 'Compartir cancelado';

  @override
  String get openDocumentsBackup => 'Documentos y respaldo';

  @override
  String get settingsBackupSection => 'Respaldo y exportación';
}
