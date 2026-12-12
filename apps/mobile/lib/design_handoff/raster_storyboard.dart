import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'package:muru_mobile/design_handoff/screen_catalog.dart';

/// Layout-faithful wireframe PNGs mirroring each flow Home (VM-safe).
/// Flutter `toImage` works here but PNG encode hangs; these frames keep
/// real screen regions (app bar, fields, chips, lists, CTAs) for designers.
class RasterStoryboard {
  RasterStoryboard({
    required this.outputDir,
  });

  final Directory outputDir;

  Future<File> write(ScreenCatalogEntry entry) async {
    final width = entry.surface == HandoffSurface.admin ? 1280 : 390;
    final height = entry.surface == HandoffSurface.admin ? 800 : 844;
    final canvas = _WireCanvas(width: width, height: height);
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
    if (entry.state == HandoffStateKind.empty ||
        entry.state == HandoffStateKind.error) {
      c.stateBanner(entry.state);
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
  bool _empty(ScreenCatalogEntry e) => e.state == HandoffStateKind.empty;

  String _title(ScreenCatalogEntry entry) {
    final es = _es(entry);
    switch (entry.module) {
      case 'cimientos':
        return es ? 'Muru' : 'Muru';
      case 'primer':
        return es ? 'Muru - Primer producto' : 'Muru - First product';
      case 'salud':
        return es ? 'Muru - Salud completa' : 'Muru - Full health';
      case 'incidents':
        return es ? 'Muru - Incidencias' : 'Muru - Incidents';
      case 'care_tasks':
        return es ? 'Muru - Tareas de cuidado' : 'Muru - Care tasks';
      case 'history':
        return es ? 'Muru - Historial' : 'Muru - History';
      case 'expenses':
        return es ? 'Muru - Gastos' : 'Muru - Expenses';
      case 'services':
        return es ? 'Muru - Servicios' : 'Muru - Services';
      case 'soft_gate':
        return 'Feature soft-gate';
      case 'admin_login':
      case 'catalog':
        return 'Muru plan catalog admin';
      default:
        return 'Muru';
    }
  }

  void _cimientos(_WireCanvas c, ScreenCatalogEntry entry) {
    final es = _es(entry);
    c.section(es ? 'Hogar' : 'Household');
    if (_empty(entry)) {
      c.note(es ? 'Aun no hay hogar. Crea uno para empezar.' : 'No household yet.');
    } else {
      c.field(es ? 'Nombre del hogar' : 'Household name',
          value: _happy(entry) ? 'Casa Luna' : '');
      c.field(es ? 'Codigo de invitacion' : 'Invite code',
          value: _happy(entry) ? 'AB12CD' : '');
    }
    c.primaryButton(es ? 'Crear hogar' : 'Create household');
    c.secondaryButton(es ? 'Mostrar codigo de invitacion' : 'Show invite code');
    c.secondaryButton(es ? 'Aceptar invitacion' : 'Accept invite');
    c.secondaryButton('Sync');
    if (entry.state == HandoffStateKind.error) {
      c.errorLine(es ? 'Error de sync. Reintenta.' : 'Sync error. Retry.');
    }
  }

  void _primer(_WireCanvas c, ScreenCatalogEntry entry) {
    final es = _es(entry);
    c.section(es ? 'Perfil de mascota' : 'Pet profile');
    c.field(es ? 'Nombre' : 'Pet name',
        value: _happy(entry) ? 'Luna' : '');
    c.field(es ? 'Especie / raza' : 'Species / breed',
        value: _happy(entry) ? 'Perro - Mestizo' : '');
    c.primaryButton(es ? 'Guardar perfil' : 'Save profile');
    c.section(es ? 'Comida y calendario' : 'Feeding & calendar');
    c.secondaryButton(es ? 'Registrar comida' : 'Log feeding');
    c.secondaryButton(es ? 'Vincular calendario' : 'Link calendar');
    c.section(es ? 'Documentos' : 'Documents');
    if (_empty(entry)) {
      c.listRow(es ? '(sin documentos)' : '(no documents)');
    } else {
      c.listRow(es ? 'vacuna.pdf - 120 KB' : 'vaccine.pdf - 120 KB');
    }
    c.secondaryButton(es ? 'Guardar documento' : 'Save document');
    if (entry.state == HandoffStateKind.error) {
      c.errorLine(es ? 'Cuota de archivo excedida.' : 'Archive quota exceeded.');
    }
  }

  void _salud(_WireCanvas c, ScreenCatalogEntry entry) {
    final es = _es(entry);
    c.note(es
        ? 'Solo registros — Muru nunca diagnostica ni cambia tratamientos.'
        : 'Records only — Muru never diagnoses or changes treatments.');
    c.primaryButton(es ? 'Abrir mascota activa' : 'Open active pet');
    c.section(es ? 'Peso y notas' : 'Weight & notes');
    c.field(es ? 'Peso (kg)' : 'Weight (kg)',
        value: _happy(entry) ? '12.4' : '');
    c.field(es ? 'Nota clinica' : 'Clinical note',
        value: _happy(entry) ? 'Control rutinario' : '');
    c.primaryButton(es ? 'Guardar peso' : 'Save weight');
    c.section(es ? 'Vault de salud' : 'Health vault');
    if (_empty(entry)) {
      c.listRow(es ? '(vault vacio)' : '(empty vault)');
    } else {
      c.listRow(es ? 'lab-2026-01.pdf' : 'lab-2026-01.pdf');
      c.listRow(es ? 'plan-alimentacion.txt' : 'feeding-plan.txt');
    }
    c.secondaryButton(es ? 'Subir a vault' : 'Upload to vault');
    if (entry.state == HandoffStateKind.error) {
      c.errorLine(es ? 'Salud en solo lectura.' : 'Health is read-only.');
    }
  }

  void _incidents(_WireCanvas c, ScreenCatalogEntry entry) {
    final es = _es(entry);
    c.note(es
        ? 'Solo registros — Muru nunca diagnostica ni cambia tratamientos.'
        : 'Records only — Muru never diagnoses or changes treatments.');
    c.primaryButton(es ? 'Abrir mascota activa' : 'Open active pet');
    c.secondaryButton(es ? 'Abrir mascota archivada' : 'Open archived pet');
    c.section(es ? 'Tipo de incidencia' : 'Incident kind');
    c.chipRow(es
        ? const ['Vomito', 'Diarrea', 'No comio', 'Tos', 'Letargo', 'Otro']
        : const ['Vomit', 'Diarrhea', 'Did not eat', 'Cough', 'Lethargy', 'Other'],
        selected: _happy(entry) || entry.state == HandoffStateKind.prompt
            ? (es ? 'Vomito' : 'Vomit')
            : null);
    if (entry.state == HandoffStateKind.prompt) {
      c.section(es ? 'Prompt de feeding' : 'Feeding prompt');
      c.note(es
          ? 'No comio — ¿Anotar tambien como incidencia?'
          : 'Did not eat — also log as incident?');
      c.primaryButton(es ? 'Si, anotar incidencia' : 'Yes, log incident');
      c.secondaryButton(es ? 'No, gracias' : 'No thanks');
      return;
    }
    c.section(es ? 'Detalle' : 'Details');
    c.dropdown(es ? 'Severidad' : 'Severity',
        value: _happy(entry)
            ? (es ? 'Leve' : 'Mild')
            : (es ? 'Seleccionar…' : 'Select…'));
    c.field(es ? 'Duracion (minutos)' : 'Duration (minutes)',
        value: _happy(entry) ? '15' : '');
    c.field(es ? 'Duracion (texto)' : 'Duration (text)',
        value: _happy(entry) ? 'unos minutos' : '');
    c.field(es ? 'Nota para otro' : 'Other note',
        value: entry.state == HandoffStateKind.error ? '' : '');
    c.checkbox(es ? 'Tambien en Salud' : 'Also save to Salud',
        checked: _happy(entry));
    c.primaryButton(es ? 'Guardar rapido' : 'Quick save');
    c.secondaryButton(es ? 'Mas informacion' : 'More information');
    if (_empty(entry)) {
      c.note(es ? 'Sin mascota activa — abre una primero.' : 'No active pet.');
    }
    if (entry.state == HandoffStateKind.error) {
      c.errorLine(es
          ? 'Falta nota para tipo Otro.'
          : 'Other note is required.');
    }
  }

  void _care(_WireCanvas c, ScreenCatalogEntry entry) {
    final es = _es(entry);
    c.primaryButton(es ? 'Abrir mascota activa' : 'Open active pet');
    c.section(es ? 'Tareas' : 'Tasks');
    if (_empty(entry)) {
      c.listRow(es ? '(sin tareas pendientes)' : '(no open tasks)');
    } else {
      c.listRow(es ? 'Medicacion manana - pendiente' : 'Morning meds - open');
      c.listRow(es ? 'Paseo - pendiente' : 'Walk - open');
    }
    c.primaryButton(es ? 'Completar tarea' : 'Complete care task');
    c.secondaryButton(es ? 'Atribuir cuidador' : 'Attribute caregiver');
    if (entry.state == HandoffStateKind.error) {
      c.errorLine(es ? 'Tareas en solo lectura.' : 'Care tasks read-only.');
    }
  }

  void _history(_WireCanvas c, ScreenCatalogEntry entry) {
    final es = _es(entry);
    c.section(es ? 'Feed del hogar' : 'Household feed');
    if (_empty(entry)) {
      c.listRow(es ? '(historial vacio)' : '(empty history)');
    } else {
      c.listRow(es
          ? 'Hoy - Vomito - Luna - 09:12'
          : 'Today - Vomit - Luna - 09:12');
      c.listRow(es
          ? 'Ayer - Peso 12.4 kg - Luna'
          : 'Yesterday - Weight 12.4 kg - Luna');
    }
    c.primaryButton(es ? 'Filtro clinico' : 'Clinical filter');
    c.secondaryButton(es ? 'Abrir peso' : 'Open weight');
    c.secondaryButton(es ? 'Abrir incidencia' : 'Open incident');
  }

  void _expenses(_WireCanvas c, ScreenCatalogEntry entry) {
    final es = _es(entry);
    c.section(es ? 'Moneda del hogar' : 'Household currency');
    c.dropdown(es ? 'Moneda' : 'Currency',
        value: _happy(entry) ? 'CRC' : (es ? 'Seleccionar…' : 'Select…'));
    c.section(es ? 'Gasto compartido' : 'Shared expense');
    c.field(es ? 'Monto' : 'Amount', value: _happy(entry) ? '10.00' : '');
    c.field(es ? 'Concepto' : 'Description',
        value: _happy(entry) ? (es ? 'Comida' : 'Food') : '');
    c.primaryButton(es ? 'Guardar gasto compartido' : 'Save shared expense');
    c.note(es
        ? 'Total hogar: ${_happy(entry) ? '10.00' : '—'}'
        : 'Household total: ${_happy(entry) ? '10.00' : '—'}');
    if (entry.state == HandoffStateKind.error || _empty(entry)) {
      c.errorLine(es ? 'Define la moneda primero.' : 'Set currency first.');
    }
  }

  void _services(_WireCanvas c, ScreenCatalogEntry entry) {
    final es = _es(entry);
    if (entry.state == HandoffStateKind.stub) {
      c.section(es ? 'Reserva in-app' : 'In-app booking');
      c.note(es
          ? 'Sin marketplace: este stub rechaza la reserva in-app.'
          : 'No marketplace: stub rejects in-app booking.');
      c.primaryButton(es ? 'Intentar reserva in-app' : 'Attempt in-app booking');
      c.errorLine(es ? 'no-marketplace' : 'no-marketplace');
      return;
    }
    c.section(es ? 'Contacto de servicio' : 'Service contact');
    c.field(es ? 'Nombre' : 'Name',
        value: _happy(entry) ? 'Dr. Mora' : '');
    c.field(es ? 'Telefono' : 'Phone',
        value: _happy(entry) ? '+506 8888-0000' : '');
    c.primaryButton(es ? 'Guardar contacto' : 'Save contact');
    c.section(es ? 'Cita externa' : 'External appointment');
    c.field('URL', value: _happy(entry) ? 'https://vet.example/book' : '');
    c.secondaryButton(es ? 'Guardar cita' : 'Save appointment');
    c.secondaryButton(es ? 'Abrir URL de reserva' : 'Open booking URL');
    if (entry.state == HandoffStateKind.error) {
      c.errorLine(es ? 'Falta URL de reserva.' : 'Missing booking URL.');
    }
    if (_empty(entry)) {
      c.note(es ? 'Sin contactos aun.' : 'No contacts yet.');
    }
  }

  void _softGate(_WireCanvas c, ScreenCatalogEntry entry) {
    final es = _es(entry);
    c.section(es ? 'Features del plan' : 'Plan features');
    c.listRow('AI advice');
    c.listRow('Plus permissions');
    c.primaryButton(es ? 'Entrar a AI' : 'Enter AI');
    c.secondaryButton(es ? 'Abrir Plus' : 'Open Plus');
    c.secondaryButton('Sync entitlements');
    if (entry.state == HandoffStateKind.error) {
      c.errorLine(es ? 'soft-gated-ai — actualiza el plan.' : 'soft-gated-ai');
    }
    if (_empty(entry)) {
      c.note(es ? 'Idle — sin intento aun.' : 'Idle — no attempt yet.');
    }
  }

  void _adminLogin(_WireCanvas c, ScreenCatalogEntry entry) {
    c.section('Admin login');
    if (_happy(entry)) {
      c.note('Signed in as ops@muru.local');
      c.primaryButton('Continue to catalog');
      return;
    }
    c.field('Email', value: _empty(entry) ? '' : 'ops@muru.local');
    c.field('Password', value: _empty(entry) ? '' : '••••••••');
    c.primaryButton('Login');
    if (entry.state == HandoffStateKind.error) {
      c.errorLine('Login failed — check credentials.');
    }
  }

  void _adminCatalog(_WireCanvas c, ScreenCatalogEntry entry) {
    c.section('Plan catalog editor');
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
    c.field('maxPets', value: _happy(entry) ? '6' : '');
    c.secondaryButton('Save family');
    if (entry.state == HandoffStateKind.error) {
      c.errorLine('Save tier failed.');
    }
  }
}

/// Mutable y-cursor canvas for no-polish layout wireframes.
class _WireCanvas {
  _WireCanvas({required this.width, required this.height})
      : image = img.Image(width: width, height: height) {
    img.fill(image, color: img.ColorRgb8(248, 248, 248));
  }

  final int width;
  final int height;
  final img.Image image;
  int y = 0;

  static final _ink = img.ColorRgb8(25, 25, 25);
  static final _muted = img.ColorRgb8(90, 90, 90);
  static final _bar = img.ColorRgb8(30, 60, 90);
  static final _primary = img.ColorRgb8(30, 90, 140);
  static final _line = img.ColorRgb8(180, 180, 180);
  static final _fieldBg = img.ColorRgb8(255, 255, 255);
  static final _chipBg = img.ColorRgb8(230, 235, 240);
  static final _chipOn = img.ColorRgb8(180, 210, 235);
  static final _errBg = img.ColorRgb8(255, 220, 220);
  static final _emptyBg = img.ColorRgb8(230, 230, 230);

  void appBar(String title) {
    img.fillRect(image, x1: 0, y1: 0, x2: width, y2: 56, color: _bar);
    _text(12, 20, _clip(title, width ~/ 8), img.ColorRgb8(255, 255, 255));
    y = 64;
  }

  void stateBanner(HandoffStateKind state) {
    final empty = state == HandoffStateKind.empty;
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: width,
      y2: y + 40,
      color: empty ? _emptyBg : _errBg,
    );
    _text(
      12,
      y + 12,
      empty ? 'EMPTY STATE' : 'ERROR STATE',
      _ink,
    );
    y += 48;
  }

  void section(String label) {
    y += 6;
    _text(12, y, _clip(label.toUpperCase(), 40), _muted);
    y += 22;
  }

  void note(String text) {
    for (final line in _wrap(text, width ~/ 7)) {
      _text(12, y, line, _muted);
      y += 16;
      if (y > height - 20) return;
    }
    y += 6;
  }

  void errorLine(String text) {
    img.fillRect(
      image,
      x1: 8,
      y1: y,
      x2: width - 8,
      y2: y + 28,
      color: _errBg,
    );
    _text(14, y + 8, _clip(text, width ~/ 7), img.ColorRgb8(120, 20, 20));
    y += 36;
  }

  void field(String label, {String value = ''}) {
    _text(12, y, _clip(label, 40), _muted);
    y += 16;
    img.fillRect(
      image,
      x1: 12,
      y1: y,
      x2: width - 12,
      y2: y + 36,
      color: _fieldBg,
    );
    img.drawRect(
      image,
      x1: 12,
      y1: y,
      x2: width - 12,
      y2: y + 36,
      color: _line,
    );
    _text(18, y + 10, value.isEmpty ? ' ' : _clip(value, width ~/ 8), _ink);
    y += 44;
  }

  void primaryButton(String label) {
    img.fillRect(
      image,
      x1: 12,
      y1: y,
      x2: width - 12,
      y2: y + 40,
      color: _primary,
    );
    _text(20, y + 12, _clip(label, width ~/ 8), img.ColorRgb8(255, 255, 255));
    y += 48;
  }

  void secondaryButton(String label) {
    img.drawRect(
      image,
      x1: 12,
      y1: y,
      x2: width - 12,
      y2: y + 36,
      color: _primary,
    );
    _text(20, y + 10, _clip(label, width ~/ 8), _primary);
    y += 44;
  }

  void chipRow(List<String> labels, {String? selected}) {
    var x = 12;
    final rowY = y;
    for (final label in labels.take(8)) {
      final w = (label.length * 7 + 20).clamp(48, 120);
      if (x + w > width - 12) {
        x = 12;
        y = rowY + 34;
      }
      final on = selected == label;
      img.fillRect(
        image,
        x1: x,
        y1: y,
        x2: x + w,
        y2: y + 28,
        color: on ? _chipOn : _chipBg,
      );
      img.drawRect(
        image,
        x1: x,
        y1: y,
        x2: x + w,
        y2: y + 28,
        color: _line,
      );
      _text(x + 8, y + 8, label, _ink);
      x += w + 8;
    }
    y += 36;
  }

  void listRow(String text) {
    img.fillRect(
      image,
      x1: 12,
      y1: y,
      x2: width - 12,
      y2: y + 32,
      color: _fieldBg,
    );
    img.drawRect(
      image,
      x1: 12,
      y1: y,
      x2: width - 12,
      y2: y + 32,
      color: _line,
    );
    _text(18, y + 9, _clip(text, width ~/ 7), _ink);
    y += 36;
  }

  void checkbox(String label, {required bool checked}) {
    img.drawRect(image, x1: 12, y1: y, x2: 28, y2: y + 16, color: _ink);
    if (checked) {
      img.fillRect(image, x1: 15, y1: y + 3, x2: 25, y2: y + 13, color: _primary);
    }
    _text(36, y + 2, _clip(label, 36), _ink);
    y += 28;
  }

  void dropdown(String label, {required String value}) {
    _text(12, y, _clip(label, 40), _muted);
    y += 16;
    img.fillRect(
      image,
      x1: 12,
      y1: y,
      x2: width - 12,
      y2: y + 36,
      color: _fieldBg,
    );
    img.drawRect(
      image,
      x1: 12,
      y1: y,
      x2: width - 12,
      y2: y + 36,
      color: _line,
    );
    _text(18, y + 10, _clip(value, width ~/ 8), _ink);
    _text(width - 28, y + 10, 'v', _muted);
    y += 44;
  }

  void switchRow(String label, {required bool on}) {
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
    y += 30;
  }

  void cardTitle(String title) {
    y += 8;
    img.fillRect(
      image,
      x1: 8,
      y1: y,
      x2: width - 8,
      y2: y + 28,
      color: _chipBg,
    );
    _text(16, y + 8, _clip(title, 40), _ink);
    y += 34;
  }

  void _text(int x, int ty, String text, img.Color color) {
    if (ty < 0 || ty > height - 12) return;
    img.drawString(image, text, font: img.arial14, x: x, y: ty, color: color);
  }

  String _clip(String text, int maxChars) {
    final safe = text.replaceAll(RegExp(r'[^\x20-\x7E]'), '?');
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
