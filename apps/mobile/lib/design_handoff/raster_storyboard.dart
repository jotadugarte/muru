import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'package:muru_mobile/design_handoff/screen_catalog.dart';

/// Layout placeholders for designer Nata (VM-safe; Flutter PNG encode hangs).
class RasterStoryboard {
  RasterStoryboard({required this.outputDir});

  final Directory outputDir;

  Future<File> write(ScreenCatalogEntry entry) async {
    final width = entry.surface == HandoffSurface.admin ? 1280 : 390;
    final height = entry.surface == HandoffSurface.admin ? 800 : 844;
    final canvas = _WireCanvas(
      width: width,
      height: height,
      mobileChrome: entry.surface == HandoffSurface.mobile,
    );
    _paintScreen(canvas, entry);
    return _persist(canvas.image, entry);
  }

  Future<List<File>> writeAll(Iterable<ScreenCatalogEntry> entries) async {
    final out = <File>[];
    for (final e in entries.take(500)) {
      out.add(await write(e));
    }
    return out;
  }

  Future<File> _persist(img.Image image, ScreenCatalogEntry entry) async {
    final bytes = Uint8List.fromList(img.encodePng(image));
    assert(bytes.length > 500, 'post: png size');
    await outputDir.create(recursive: true);
    final file = File('${outputDir.path}/${entry.pngFileName}');
    await file.writeAsBytes(bytes, flush: true);
    assert(file.existsSync(), 'post: written');
    return file;
  }

  void _paintScreen(_WireCanvas c, ScreenCatalogEntry entry) {
    c.appBar(_title(entry));
    c.purposeStrip(_purpose(entry));
    if (entry.state == HandoffStateKind.error ||
        entry.state == HandoffStateKind.stub) {
      c.errorCard(
        title: _errorTitle(entry),
        body: _errorBody(entry),
        retry: entry.locale == 'es' ? 'Reintentar' : 'Retry',
        dismiss: entry.locale == 'es' ? 'Cerrar' : 'Dismiss',
      );
    } else if (entry.state == HandoffStateKind.empty) {
      c.emptyCard(
        title: _emptyTitle(entry),
        body: _emptyBody(entry),
      );
    }
    switch (entry.module) {
      case 'cimientos':
        _cimientos(c, entry);
        return;
      case 'primer':
        _primer(c, entry);
        return;
      case 'salud':
        _salud(c, entry);
        return;
      case 'incidents':
        _incidents(c, entry);
        return;
      case 'care_tasks':
        _care(c, entry);
        return;
      case 'history':
        _history(c, entry);
        return;
      case 'expenses':
        _expenses(c, entry);
        return;
      case 'services':
        _services(c, entry);
        return;
      case 'soft_gate':
        _softGate(c, entry);
        return;
      case 'admin_login':
        _adminLogin(c, entry);
        return;
      case 'catalog':
        _adminCatalog(c, entry);
        return;
      default:
        c.note('Unknown module ${entry.module}');
    }
  }

  bool _es(ScreenCatalogEntry e) => e.locale == 'es';
  bool _happy(ScreenCatalogEntry e) => e.state == HandoffStateKind.happy;

  String _title(ScreenCatalogEntry entry) {
    final es = _es(entry);
    return switch (entry.module) {
      'cimientos' => 'Muru',
      'primer' => es ? 'Muru - Primer producto' : 'Muru - First product',
      'salud' => es ? 'Muru - Salud completa' : 'Muru - Full health',
      'incidents' => es ? 'Muru - Incidencias' : 'Muru - Incidents',
      'care_tasks' => es ? 'Muru - Tareas de cuidado' : 'Muru - Care tasks',
      'history' => es ? 'Muru - Historial' : 'Muru - History',
      'expenses' => es ? 'Muru - Gastos' : 'Muru - Expenses',
      'services' => es ? 'Muru - Servicios' : 'Muru - Services',
      'soft_gate' => 'Feature soft-gate',
      'admin_login' || 'catalog' => 'Muru plan catalog admin',
      _ => 'Muru',
    };
  }

  String _purpose(ScreenCatalogEntry entry) {
    final es = _es(entry);
    return switch (entry.module) {
      'cimientos' =>
        es ? 'Pantalla: hogar e invitaciones' : 'Screen: household & invites',
      'primer' => es
          ? 'Pantalla: perfil / comida / docs'
          : 'Screen: profile / feeding / docs',
      'salud' =>
        es ? 'Pantalla: peso, notas y vault' : 'Screen: weight, notes & vault',
      'incidents' =>
        es ? 'Pantalla: crear incidencia' : 'Screen: create incident',
      'care_tasks' =>
        es ? 'Pantalla: tareas de cuidado' : 'Screen: care tasks',
      'history' =>
        es ? 'Pantalla: historial del hogar' : 'Screen: household history',
      'expenses' =>
        es ? 'Pantalla: gastos compartidos' : 'Screen: shared expenses',
      'services' => es
          ? 'Pantalla: contactos y citas'
          : 'Screen: contacts & appointments',
      'soft_gate' =>
        es ? 'Pantalla: permiso de plan (AI/Plus)' : 'Screen: plan soft-gate',
      'admin_login' => 'Screen: admin login',
      'catalog' => 'Screen: plan catalog editor',
      _ => 'Screen',
    };
  }

  String _errorTitle(ScreenCatalogEntry entry) {
    final es = _es(entry);
    return switch (entry.module) {
      'cimientos' => es ? 'No se pudo sincronizar' : 'Sync failed',
      'primer' =>
        es ? 'No se pudo guardar el documento' : 'Could not save document',
      'salud' => es ? 'Salud en solo lectura' : 'Health is read-only',
      'incidents' => es ? 'No se guardo la incidencia' : 'Incident not saved',
      'care_tasks' =>
        es ? 'No se pudo completar la tarea' : 'Could not complete task',
      'expenses' =>
        es ? 'Falta la moneda del hogar' : 'Household currency required',
      'services' => entry.state == HandoffStateKind.stub
          ? (es ? 'Reserva in-app no disponible' : 'In-app booking unavailable')
          : (es ? 'Falta URL de reserva' : 'Booking URL missing'),
      'soft_gate' => es ? 'AI no esta en tu plan' : 'AI not on your plan',
      'admin_login' => 'Login failed',
      'catalog' => 'Save tier failed',
      _ => es ? 'Algo salio mal' : 'Something went wrong',
    };
  }

  String _errorBody(ScreenCatalogEntry entry) {
    final es = _es(entry);
    return switch (entry.module) {
      'cimientos' => es
          ? 'El sync con el servidor fallo. Revisa la conexion y reintenta.'
          : 'Server sync failed. Check connection and retry.',
      'primer' => es
          ? 'La cuota de archivos esta llena. Libera espacio o cierra el aviso.'
          : 'Document quota is full. Free space or dismiss.',
      'salud' => es
          ? 'No tienes permiso de escritura. Pide acceso al dueno o cierra.'
          : 'No write permission. Ask the owner or dismiss.',
      'incidents' => es
          ? 'Elegiste Otro sin nota. Completa Nota para otro y reintenta Guardar.'
          : 'You chose Other without a note. Fill Other note and retry Save.',
      'care_tasks' => es
          ? 'Las tareas estan en solo lectura. No se marco como hecha.'
          : 'Tasks are read-only. Completion was blocked.',
      'expenses' => es
          ? 'Elige la moneda (ej. CRC) antes de guardar el gasto.'
          : 'Pick a currency (e.g. CRC) before saving the expense.',
      'services' => entry.state == HandoffStateKind.stub
          ? (es
              ? 'Muru no agenda citas in-app. Usa contacto o URL externa.'
              : 'Muru does not book in-app. Use contact or external URL.')
          : (es
              ? 'Pega una URL de reserva valida y vuelve a intentar.'
              : 'Paste a valid booking URL and try again.'),
      'soft_gate' => es
          ? 'Actualiza el plan para usar AI, o cierra este aviso.'
          : 'Upgrade the plan to use AI, or dismiss.',
      'admin_login' => 'Check email or password, then retry Login.',
      'catalog' => 'Tier values were not saved. Fix fields and retry Save.',
      _ => es ? 'Reintenta o cierra el aviso.' : 'Retry or dismiss.',
    };
  }

  String _emptyTitle(ScreenCatalogEntry entry) {
    final es = _es(entry);
    return switch (entry.module) {
      'cimientos' => es ? 'Aun no hay hogar' : 'No household yet',
      'primer' => es ? 'Sin perfil de mascota' : 'No pet profile yet',
      'salud' => es ? 'Vault vacio' : 'Empty vault',
      'incidents' => es ? 'Sin mascota activa' : 'No active pet',
      'care_tasks' => es ? 'Sin tareas pendientes' : 'No open tasks',
      'history' => es ? 'Historial vacio' : 'Empty history',
      'expenses' => es ? 'Moneda sin definir' : 'Currency not set',
      'services' => es ? 'Sin contactos' : 'No contacts yet',
      'soft_gate' => es ? 'Sin intento aun' : 'Idle - no attempt yet',
      'admin_login' => 'Ready to sign in',
      _ => es ? 'Nada que mostrar' : 'Nothing to show',
    };
  }

  String _emptyBody(ScreenCatalogEntry entry) {
    final es = _es(entry);
    return switch (entry.module) {
      'cimientos' => es
          ? 'Crea un hogar para invitar cuidadores y sincronizar.'
          : 'Create a household to invite caregivers and sync.',
      'primer' => es
          ? 'Escribe el nombre de la mascota para empezar el perfil.'
          : 'Enter a pet name to start the profile.',
      'salud' => es
          ? 'Abre una mascota para registrar peso y archivos.'
          : 'Open a pet to log weight and files.',
      'incidents' => es
          ? 'Abre una mascota activa antes de crear una incidencia.'
          : 'Open an active pet before creating an incident.',
      'care_tasks' => es
          ? 'Cuando haya tareas, apareceran en esta lista.'
          : 'Open tasks will appear in this list.',
      'history' => es
          ? 'Los eventos del hogar se listaran aqui.'
          : 'Household events will list here.',
      'expenses' => es
          ? 'Define CRC (u otra moneda) antes de cargar gastos.'
          : 'Set CRC (or another currency) before expenses.',
      'services' => es
          ? 'Agrega un vet u otro contacto de servicio.'
          : 'Add a vet or other service contact.',
      'soft_gate' => es
          ? 'Toca Entrar a AI cuando quieras probar el permiso.'
          : 'Tap Enter AI when you want to test the gate.',
      'admin_login' => 'Enter ops email and password.',
      _ => '',
    };
  }

  void _cimientos(_WireCanvas c, ScreenCatalogEntry entry) {
    final es = _es(entry);
    c.section(es ? 'HOGAR' : 'HOUSEHOLD');
    c.field(es ? 'Nombre del hogar' : 'Household name',
        value: _happy(entry) ? 'Casa Luna' : '');
    c.field(es ? 'Codigo de invitacion' : 'Invite code',
        value: _happy(entry) ? 'AB12CD' : '');
    c.primaryButton(es ? 'Crear hogar' : 'Create household');
    c.secondaryButton(es ? 'Mostrar codigo' : 'Show invite code');
    c.secondaryButton(es ? 'Aceptar invitacion' : 'Accept invite');
    c.secondaryButton('Sync');
  }

  void _primer(_WireCanvas c, ScreenCatalogEntry entry) {
    final es = _es(entry);
    c.section(es ? 'PERFIL DE MASCOTA' : 'PET PROFILE');
    c.field(es ? 'Nombre' : 'Pet name', value: _happy(entry) ? 'Luna' : '');
    c.field(es ? 'Especie / raza' : 'Species / breed',
        value: _happy(entry) ? (es ? 'Perro - Mestizo' : 'Dog - Mixed') : '');
    c.primaryButton(es ? 'Guardar perfil' : 'Save profile');
    c.section(es ? 'COMIDA Y CALENDARIO' : 'FEEDING & CALENDAR');
    c.secondaryButton(es ? 'Registrar comida' : 'Log feeding');
    c.secondaryButton(es ? 'Vincular calendario' : 'Link calendar');
    c.section(es ? 'DOCUMENTOS' : 'DOCUMENTS');
    c.listRow(_happy(entry)
        ? 'vacuna.pdf - 120 KB'
        : (es ? '(sin documentos)' : '(no documents)'));
    c.secondaryButton(es ? 'Guardar documento' : 'Save document');
  }

  void _salud(_WireCanvas c, ScreenCatalogEntry entry) {
    final es = _es(entry);
    c.note(es
        ? 'Solo registros - Muru nunca diagnostica ni cambia tratamientos.'
        : 'Records only - Muru never diagnoses or changes treatments.');
    c.primaryButton(es ? 'Abrir mascota activa' : 'Open active pet');
    c.section(es ? 'PESO Y NOTAS' : 'WEIGHT & NOTES');
    c.field(es ? 'Peso (kg)' : 'Weight (kg)',
        value: _happy(entry) ? '12.4' : '');
    c.field(es ? 'Nota clinica' : 'Clinical note',
        value: _happy(entry) ? (es ? 'Control rutinario' : 'Routine check') : '');
    c.primaryButton(es ? 'Guardar peso' : 'Save weight');
    c.section(es ? 'VAULT DE SALUD' : 'HEALTH VAULT');
    if (_happy(entry)) {
      c.listRow('lab-2026-01.pdf');
      c.listRow(es ? 'plan-alimentacion.txt' : 'feeding-plan.txt');
    } else {
      c.listRow(es ? '(vault vacio)' : '(empty vault)');
    }
    c.secondaryButton(es ? 'Subir a vault' : 'Upload to vault');
  }

  void _incidents(_WireCanvas c, ScreenCatalogEntry entry) {
    final es = _es(entry);
    c.note(es
        ? 'Solo registros - Muru nunca diagnostica ni cambia tratamientos.'
        : 'Records only - Muru never diagnoses or changes treatments.');
    c.primaryButton(es ? 'Abrir mascota activa' : 'Open active pet');
    c.secondaryButton(es ? 'Abrir mascota archivada' : 'Open archived pet');
    if (entry.state == HandoffStateKind.prompt) {
      c.section(es ? 'PROMPT FEEDING' : 'FEEDING PROMPT');
      c.note(es
          ? 'Luna no comio. Anotar tambien como incidencia?'
          : 'Luna did not eat. Also log as incident?');
      c.primaryButton(es ? 'Si, anotar incidencia' : 'Yes, log incident');
      c.secondaryButton(es ? 'No, gracias' : 'No thanks');
      return;
    }
    c.section(es ? 'TIPO DE INCIDENCIA' : 'INCIDENT KIND');
    c.chipRow(
      es
          ? const ['Vomito', 'Diarrea', 'No comio', 'Tos', 'Letargo', 'Otro']
          : const [
              'Vomit',
              'Diarrhea',
              'Did not eat',
              'Cough',
              'Lethargy',
              'Other'
            ],
      selected: _happy(entry) ? (es ? 'Vomito' : 'Vomit') : null,
    );
    c.section(es ? 'DETALLE' : 'DETAILS');
    c.dropdown(es ? 'Severidad' : 'Severity',
        value: _happy(entry)
            ? (es ? 'Leve' : 'Mild')
            : (es ? 'Seleccionar...' : 'Select...'));
    c.field(es ? 'Duracion (minutos)' : 'Duration (minutes)',
        value: _happy(entry) ? '15' : '');
    c.field(es ? 'Duracion (texto)' : 'Duration (text)',
        value: _happy(entry) ? 'unos minutos' : '');
    c.field(es ? 'Nota para otro' : 'Other note', value: '');
    c.checkbox(es ? 'Tambien en Salud' : 'Also save to Salud',
        checked: _happy(entry));
    c.primaryButton(es ? 'Guardar rapido' : 'Quick save');
    c.secondaryButton(es ? 'Mas informacion' : 'More information');
  }

  void _care(_WireCanvas c, ScreenCatalogEntry entry) {
    final es = _es(entry);
    c.primaryButton(es ? 'Abrir mascota activa' : 'Open active pet');
    c.section(es ? 'TAREAS' : 'TASKS');
    if (_happy(entry)) {
      c.listRow(es ? 'Medicacion manana - pendiente' : 'Morning meds - open');
      c.listRow(es ? 'Paseo - pendiente' : 'Walk - open');
    } else {
      c.listRow(es ? '(sin tareas pendientes)' : '(no open tasks)');
    }
    c.primaryButton(es ? 'Completar tarea' : 'Complete care task');
    c.secondaryButton(es ? 'Atribuir cuidador' : 'Attribute caregiver');
  }

  void _history(_WireCanvas c, ScreenCatalogEntry entry) {
    final es = _es(entry);
    c.section(es ? 'FEED DEL HOGAR' : 'HOUSEHOLD FEED');
    if (_happy(entry)) {
      c.listRow(es
          ? 'Hoy - Vomito - Luna - 09:12'
          : 'Today - Vomit - Luna - 09:12');
      c.listRow(es
          ? 'Ayer - Peso 12.4 kg - Luna'
          : 'Yesterday - Weight 12.4 kg - Luna');
    } else {
      c.listRow(es ? '(historial vacio)' : '(empty history)');
    }
    c.primaryButton(es ? 'Filtro clinico' : 'Clinical filter');
    c.secondaryButton(es ? 'Abrir peso' : 'Open weight');
    c.secondaryButton(es ? 'Abrir incidencia' : 'Open incident');
  }

  void _expenses(_WireCanvas c, ScreenCatalogEntry entry) {
    final es = _es(entry);
    c.section(es ? 'MONEDA' : 'CURRENCY');
    c.dropdown(es ? 'Moneda' : 'Currency',
        value: _happy(entry) ? 'CRC' : (es ? 'Seleccionar...' : 'Select...'));
    c.section(es ? 'GASTO COMPARTIDO' : 'SHARED EXPENSE');
    c.field(es ? 'Monto' : 'Amount', value: _happy(entry) ? '10.00' : '');
    c.field(es ? 'Concepto' : 'Description',
        value: _happy(entry) ? (es ? 'Comida' : 'Food') : '');
    c.primaryButton(es ? 'Guardar gasto compartido' : 'Save shared expense');
    c.note(es
        ? 'Total hogar: ${_happy(entry) ? '10.00' : '-'}'
        : 'Household total: ${_happy(entry) ? '10.00' : '-'}');
  }

  void _services(_WireCanvas c, ScreenCatalogEntry entry) {
    final es = _es(entry);
    if (entry.state == HandoffStateKind.stub) {
      c.section(es ? 'RESERVA IN-APP (STUB)' : 'IN-APP BOOKING (STUB)');
      c.note(es
          ? 'Sin marketplace: este flujo rechaza la reserva in-app.'
          : 'No marketplace: this flow rejects in-app booking.');
      c.primaryButton(es ? 'Intentar reserva in-app' : 'Attempt in-app booking');
      return;
    }
    c.section(es ? 'CONTACTO' : 'CONTACT');
    c.field(es ? 'Nombre' : 'Name', value: _happy(entry) ? 'Dr. Mora' : '');
    c.field(es ? 'Telefono' : 'Phone',
        value: _happy(entry) ? '+506 8888-0000' : '');
    c.primaryButton(es ? 'Guardar contacto' : 'Save contact');
    c.section(es ? 'CITA EXTERNA' : 'EXTERNAL APPOINTMENT');
    c.field('URL', value: _happy(entry) ? 'https://vet.example/book' : '');
    c.secondaryButton(es ? 'Guardar cita' : 'Save appointment');
    c.secondaryButton(es ? 'Abrir URL de reserva' : 'Open booking URL');
  }

  void _softGate(_WireCanvas c, ScreenCatalogEntry entry) {
    final es = _es(entry);
    c.section(es ? 'FEATURES DEL PLAN' : 'PLAN FEATURES');
    c.listRow('AI advice');
    c.listRow('Plus permissions');
    c.primaryButton(es ? 'Entrar a AI' : 'Enter AI');
    c.secondaryButton(es ? 'Abrir Plus' : 'Open Plus');
    c.secondaryButton('Sync entitlements');
  }

  void _adminLogin(_WireCanvas c, ScreenCatalogEntry entry) {
    c.section('ADMIN LOGIN');
    if (_happy(entry)) {
      c.note('Signed in as ops@muru.local');
      c.primaryButton('Continue to catalog');
      return;
    }
    c.field('Email',
        value: entry.state == HandoffStateKind.empty ? '' : 'ops@muru.local');
    c.field('Password',
        value: entry.state == HandoffStateKind.empty ? '' : '********');
    c.primaryButton('Login');
  }

  void _adminCatalog(_WireCanvas c, ScreenCatalogEntry entry) {
    c.section('PLAN CATALOG EDITOR');
    c.cardTitle('free');
    c.switchRow('ai', on: false);
    c.switchRow('plusPermissions', on: false);
    c.field('maxSeats', value: _happy(entry) ? '2' : '');
    c.field('maxPets', value: _happy(entry) ? '2' : '');
    c.field('maxLocalDocumentBytes', value: _happy(entry) ? '5000000' : '');
    c.primaryButton('Save free');
    c.cardTitle('family');
    c.switchRow('ai', on: true);
    c.switchRow('plusPermissions', on: true);
    c.field('maxSeats', value: _happy(entry) ? '6' : '');
    c.secondaryButton('Save family');
  }
}

class _WireCanvas {
  _WireCanvas({
    required this.width,
    required this.height,
    required this.mobileChrome,
  }) : image = img.Image(width: width, height: height) {
    img.fill(image, color: img.ColorRgb8(248, 248, 248));
    contentBottom = mobileChrome ? height - 56 : height - 8;
  }

  final int width;
  final int height;
  final bool mobileChrome;
  final img.Image image;
  late final int contentBottom;
  int y = 0;
  bool _navPainted = false;

  static final _ink = img.ColorRgb8(25, 25, 25);
  static final _muted = img.ColorRgb8(90, 90, 90);
  static final _bar = img.ColorRgb8(30, 60, 90);
  static final _primary = img.ColorRgb8(30, 90, 140);
  static final _line = img.ColorRgb8(180, 180, 180);
  static final _fieldBg = img.ColorRgb8(255, 255, 255);
  static final _chipBg = img.ColorRgb8(230, 235, 240);
  static final _chipOn = img.ColorRgb8(180, 210, 235);
  static final _errBg = img.ColorRgb8(255, 228, 228);
  static final _errBorder = img.ColorRgb8(180, 40, 40);
  static final _emptyBg = img.ColorRgb8(235, 235, 235);
  static final _purposeBg = img.ColorRgb8(232, 240, 248);

  void appBar(String title) {
    img.fillRect(image, x1: 0, y1: 0, x2: width, y2: 52, color: _bar);
    _text(12, 18, _clip(title, width ~/ 8), img.ColorRgb8(255, 255, 255));
    y = 56;
  }

  void purposeStrip(String label) {
    img.fillRect(image, x1: 0, y1: y, x2: width, y2: y + 28, color: _purposeBg);
    _text(12, y + 8, _clip(label, width ~/ 7), _primary);
    y += 34;
    _ensureNav();
  }

  void errorCard({
    required String title,
    required String body,
    required String retry,
    required String dismiss,
  }) {
    final top = y;
    const boxH = 118;
    img.fillRect(
      image,
      x1: 8,
      y1: top,
      x2: width - 8,
      y2: top + boxH,
      color: _errBg,
    );
    img.drawRect(
      image,
      x1: 8,
      y1: top,
      x2: width - 8,
      y2: top + boxH,
      color: _errBorder,
    );
    _text(16, top + 10, _clip('ERROR: $title', width ~/ 7), _errBorder);
    var ty = top + 30;
    for (final line in _wrap(body, width ~/ 7).take(3)) {
      _text(16, ty, line, _ink);
      ty += 15;
    }
    final btnY = top + boxH - 36;
    _miniBtn(16, btnY, 140, retry, filled: true);
    _miniBtn(168, btnY, 120, dismiss, filled: false);
    y = top + boxH + 10;
  }

  void emptyCard({required String title, required String body}) {
    final top = y;
    const boxH = 78;
    img.fillRect(
      image,
      x1: 8,
      y1: top,
      x2: width - 8,
      y2: top + boxH,
      color: _emptyBg,
    );
    img.drawRect(
      image,
      x1: 8,
      y1: top,
      x2: width - 8,
      y2: top + boxH,
      color: _line,
    );
    _text(16, top + 10, _clip(title, width ~/ 7), _ink);
    var ty = top + 30;
    for (final line in _wrap(body, width ~/ 7).take(2)) {
      _text(16, ty, line, _muted);
      ty += 15;
    }
    y = top + boxH + 10;
  }

  void section(String label) {
    if (y > contentBottom - 40) return;
    y += 4;
    _text(12, y, _clip(label, 42), _muted);
    y += 20;
  }

  void note(String text) {
    for (final line in _wrap(text, width ~/ 7)) {
      if (y > contentBottom - 20) return;
      _text(12, y, line, _muted);
      y += 15;
    }
    y += 4;
  }

  void field(String label, {String value = ''}) {
    if (y > contentBottom - 56) return;
    _text(12, y, _clip(label, 40), _muted);
    y += 15;
    img.fillRect(
      image,
      x1: 12,
      y1: y,
      x2: width - 12,
      y2: y + 34,
      color: _fieldBg,
    );
    img.drawRect(
      image,
      x1: 12,
      y1: y,
      x2: width - 12,
      y2: y + 34,
      color: _line,
    );
    if (value.isNotEmpty) {
      _text(18, y + 10, _clip(value, width ~/ 8), _ink);
    }
    y += 42;
  }

  void primaryButton(String label) {
    if (y > contentBottom - 48) return;
    img.fillRect(
      image,
      x1: 12,
      y1: y,
      x2: width - 12,
      y2: y + 38,
      color: _primary,
    );
    _text(20, y + 12, _clip(label, width ~/ 8), img.ColorRgb8(255, 255, 255));
    y += 46;
  }

  void secondaryButton(String label) {
    if (y > contentBottom - 44) return;
    img.drawRect(
      image,
      x1: 12,
      y1: y,
      x2: width - 12,
      y2: y + 34,
      color: _primary,
    );
    _text(20, y + 10, _clip(label, width ~/ 8), _primary);
    y += 42;
  }

  void chipRow(List<String> labels, {String? selected}) {
    var x = 12;
    final rowY = y;
    for (final label in labels.take(8)) {
      if (y > contentBottom - 36) return;
      final w = (label.length * 7 + 20).clamp(48, 120);
      if (x + w > width - 12) {
        x = 12;
        y = rowY + 32;
      }
      final on = selected == label;
      img.fillRect(
        image,
        x1: x,
        y1: y,
        x2: x + w,
        y2: y + 26,
        color: on ? _chipOn : _chipBg,
      );
      img.drawRect(
        image,
        x1: x,
        y1: y,
        x2: x + w,
        y2: y + 26,
        color: _line,
      );
      _text(x + 8, y + 7, label, _ink);
      x += w + 8;
    }
    y += 34;
  }

  void listRow(String text) {
    if (y > contentBottom - 40) return;
    img.fillRect(
      image,
      x1: 12,
      y1: y,
      x2: width - 12,
      y2: y + 30,
      color: _fieldBg,
    );
    img.drawRect(
      image,
      x1: 12,
      y1: y,
      x2: width - 12,
      y2: y + 30,
      color: _line,
    );
    _text(18, y + 8, _clip(text, width ~/ 7), _ink);
    y += 34;
  }

  void checkbox(String label, {required bool checked}) {
    if (y > contentBottom - 28) return;
    img.drawRect(image, x1: 12, y1: y, x2: 28, y2: y + 16, color: _ink);
    if (checked) {
      img.fillRect(
        image,
        x1: 15,
        y1: y + 3,
        x2: 25,
        y2: y + 13,
        color: _primary,
      );
    }
    _text(36, y + 2, _clip(label, 36), _ink);
    y += 26;
  }

  void dropdown(String label, {required String value}) {
    if (y > contentBottom - 56) return;
    _text(12, y, _clip(label, 40), _muted);
    y += 15;
    img.fillRect(
      image,
      x1: 12,
      y1: y,
      x2: width - 12,
      y2: y + 34,
      color: _fieldBg,
    );
    img.drawRect(
      image,
      x1: 12,
      y1: y,
      x2: width - 12,
      y2: y + 34,
      color: _line,
    );
    _text(18, y + 10, _clip(value, width ~/ 8), _ink);
    _text(width - 28, y + 10, 'v', _muted);
    y += 42;
  }

  void switchRow(String label, {required bool on}) {
    if (y > contentBottom - 30) return;
    _text(12, y + 4, _clip(label, 30), _ink);
    final sx = width - 56;
    img.fillRect(
      image,
      x1: sx,
      y1: y,
      x2: sx + 40,
      y2: y + 22,
      color: on ? _primary : _line,
    );
    final knobX = on ? sx + 22 : sx + 4;
    img.fillRect(
      image,
      x1: knobX,
      y1: y + 3,
      x2: knobX + 14,
      y2: y + 19,
      color: _fieldBg,
    );
    y += 28;
  }

  void cardTitle(String title) {
    if (y > contentBottom - 36) return;
    y += 6;
    img.fillRect(
      image,
      x1: 8,
      y1: y,
      x2: width - 8,
      y2: y + 26,
      color: _chipBg,
    );
    _text(16, y + 7, _clip(title, 40), _ink);
    y += 32;
  }

  void _miniBtn(int x, int by, int w, String label, {required bool filled}) {
    if (filled) {
      img.fillRect(
        image,
        x1: x,
        y1: by,
        x2: x + w,
        y2: by + 28,
        color: _errBorder,
      );
      _text(x + 12, by + 8, _clip(label, 16), img.ColorRgb8(255, 255, 255));
    } else {
      img.drawRect(
        image,
        x1: x,
        y1: by,
        x2: x + w,
        y2: by + 28,
        color: _errBorder,
      );
      _text(x + 12, by + 8, _clip(label, 16), _errBorder);
    }
  }

  void _ensureNav() {
    if (!mobileChrome || _navPainted) return;
    _navPainted = true;
    final top = height - 56;
    img.fillRect(image, x1: 0, y1: top, x2: width, y2: height, color: _fieldBg);
    img.drawRect(image, x1: 0, y1: top, x2: width, y2: height, color: _line);
    const tabs = ['Inicio', 'Salud', 'Incid.', 'Mas'];
    final slot = width ~/ tabs.length;
    for (var i = 0; i < tabs.length; i++) {
      final tx = i * slot + 18;
      _text(tx, top + 20, tabs[i], i == 2 ? _primary : _muted);
    }
  }

  void _text(int x, int ty, String text, img.Color color) {
    if (ty < 0 || ty > height - 12) return;
    img.drawString(image, text, font: img.arial14, x: x, y: ty, color: color);
  }

  String _clip(String text, int maxChars) {
    final safe = text.replaceAll(RegExp(r'[^\x20-\x7E]'), '');
    if (safe.length <= maxChars) return safe;
    return '${safe.substring(0, maxChars - 1)}...';
  }

  List<String> _wrap(String text, int widthChars) {
    final words = text.split(RegExp(r'\s+'));
    final lines = <String>[];
    var current = '';
    for (final w in words.take(80)) {
      final next = current.isEmpty ? w : '$current $w';
      if (next.length > widthChars) {
        if (current.isNotEmpty) lines.add(current);
        current = w;
      } else {
        current = next;
      }
    }
    if (current.isNotEmpty) lines.add(current);
    return lines;
  }
}
