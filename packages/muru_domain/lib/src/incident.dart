import 'clinical_note.dart';
import 'exceptions.dart';
import 'feeding.dart';
import 'local_document.dart';
import 'pet_profile.dart';
import 'salud.dart';
import 'salud_write_gate.dart';
import 'treatment_plan.dart';
import 'value_objects.dart';
import 'weight_entry.dart';

/// INC-2=A′ / REQ-INC-001 — stable kind wire codes (not Dart `.name` alone).
enum IncidentKindCode {
  vomit('vomit'),
  diarrhea('diarrhea'),
  didNotEat('did_not_eat'),
  cough('cough'),
  lethargy('lethargy'),
  other('other');

  const IncidentKindCode(this.wire);
  final String wire;

  static const Set<String> allowedWires = {
    'vomit',
    'diarrhea',
    'did_not_eat',
    'cough',
    'lethargy',
    'other',
  };

  static IncidentKindCode fromWire(String raw) {
    for (final kind in IncidentKindCode.values) {
      if (kind.wire == raw) return kind;
    }
    throw ArgumentError('Unknown IncidentKindCode: $raw');
  }
}

/// INC-SEV / REQ-INC-002
enum IncidentSeverity {
  mild('mild'),
  moderate('moderate'),
  severe('severe');

  const IncidentSeverity(this.wire);
  final String wire;

  static IncidentSeverity fromWire(String raw) {
    for (final s in IncidentSeverity.values) {
      if (s.wire == raw) return s;
    }
    throw ArgumentError('Unknown IncidentSeverity: $raw');
  }
}

class IncidentId {
  IncidentId(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('IncidentId required');
  }
  final String value;
  @override
  bool operator ==(Object other) => other is IncidentId && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

/// Optional free-text note; required when kind is `other`. REQ-INC-001
class IncidentNote {
  IncidentNote(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('IncidentNote required');
  }
  final String value;
}

/// Pet-scoped caregiver observation. REQ-INC-001 / REQ-INC-002
class Incident {
  Incident({
    required this.id,
    required this.petId,
    required this.author,
    required this.kind,
    required this.occurredAt,
    this.note,
    this.severity,
    this.durationMinutes,
    this.durationText,
    this.photoDocumentId,
    this.clinicalNoteId,
  }) {
    assert(author.value.isNotEmpty, 'pre: author Participante');
    if (kind == IncidentKindCode.other &&
        (note == null || note!.value.trim().isEmpty)) {
      throw ArgumentError('Incident kind other requires note');
    }
    if (durationMinutes != null && durationMinutes! < 0) {
      throw ArgumentError('durationMinutes >= 0');
    }
  }

  final IncidentId id;
  final PetId petId;
  final ParticipantId author;
  final IncidentKindCode kind;
  final DateTime occurredAt;
  final IncidentNote? note;
  final IncidentSeverity? severity;
  final int? durationMinutes;
  final String? durationText;
  final DocumentId? photoDocumentId;
  final ClinicalNoteId? clinicalNoteId;

  Incident copyWith({
    IncidentNote? note,
    IncidentSeverity? severity,
    int? durationMinutes,
    String? durationText,
    DocumentId? photoDocumentId,
    ClinicalNoteId? clinicalNoteId,
    bool clearClinicalNoteId = false,
  }) {
    return Incident(
      id: id,
      petId: petId,
      author: author,
      kind: kind,
      occurredAt: occurredAt,
      note: note ?? this.note,
      severity: severity ?? this.severity,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      durationText: durationText ?? this.durationText,
      photoDocumentId: photoDocumentId ?? this.photoDocumentId,
      clinicalNoteId:
          clearClinicalNoteId ? null : (clinicalNoteId ?? this.clinicalNoteId),
    );
  }
}

/// In-memory Incident aggregate + INC-3=B bridge. REQ-INC-001…005
class IncidentBook {
  IncidentBook({
    ClinicalNoteBook? notes,
    MinimalSaludLedger? salud,
    TreatmentPlanBook? plans,
    WeightChartService? weights,
  })  : notes = notes ?? ClinicalNoteBook(),
        salud = salud ?? MinimalSaludLedger(),
        plans = plans ?? TreatmentPlanBook(),
        weights = weights;

  final Map<String, Incident> _incidents = {};
  final ClinicalNoteBook notes;
  final MinimalSaludLedger salud;
  final TreatmentPlanBook plans;
  final WeightChartService? weights;
  static const int _maxRows = 5000;

  List<Incident> forPet(PetId petId) =>
      _incidents.values.where((i) => i.petId == petId).toList();

  Incident? get(IncidentId id) => _incidents[id.value];

  /// Quick or advanced create without Salud bridge. REQ-INC-001/002
  void add(Incident incident) {
    assert(_incidents.length < _maxRows, 'pre: incidents bounded');
    _incidents[incident.id.value] = incident;
    assert(_incidents.containsKey(incident.id.value), 'post: added');
  }

  /// INC-3=B — optional ClinicalNote `note` only; never diagnosis/meds/plans.
  Incident addWithOptionalSaludBridge({
    required Incident incident,
    required bool alsoSaveToSalud,
    String? bridgeBody,
  }) {
    assert(incident.author.value.isNotEmpty, 'pre: author');
    ClinicalNoteId? linked;
    if (alsoSaveToSalud) {
      // Prefer caregiver note / explicit bridge body; never invent wire codes alone.
      final body = (bridgeBody ?? incident.note?.value ?? '').trim();
      assert(body.isNotEmpty, 'pre: bridge body');
      linked = ClinicalNoteId('from-inc-${incident.id.value}');
      notes.add(
        ClinicalNote(
          id: linked,
          petId: incident.petId,
          author: incident.author,
          label: ClinicalNoteLabel.note,
          body: body,
          recordedAt: incident.occurredAt,
        ),
      );
    }
    final stored = incident.copyWith(clinicalNoteId: linked);
    add(stored);
    assert(
      !alsoSaveToSalud || stored.clinicalNoteId != null,
      'post: bridge linked',
    );
    return stored;
  }

  /// Delete unlinks and keeps ClinicalNote. INC-5b=A / REQ-INC-003
  Incident delete(IncidentId id) {
    final existing = _incidents.remove(id.value);
    if (existing == null) throw ArgumentError('Incident not found');
    final unlinked = existing.copyWith(clearClinicalNoteId: true);
    assert(!_incidents.containsKey(id.value), 'post: removed');
    if (existing.clinicalNoteId != null) {
      assert(
        notes.get(existing.clinicalNoteId!) != null,
        'post: ClinicalNote kept',
      );
    }
    return unlinked;
  }

  Never diagnose({required PetId petId, required String text}) {
    assert(petId.value.isNotEmpty, 'pre: pet');
    throw SaludGuardrailException(
      'App must never diagnose from an Incident observation',
    );
  }
}

/// INC-5a/b — reuse Salud archive gate for Incidents. REQ-INC-005
class IncidentWriteGate {
  IncidentWriteGate({required this.roster})
      : _salud = SaludWriteGate(roster: roster);
  final PetRoster roster;
  final SaludWriteGate _salud;

  void assertWritable({
    required PetId petId,
    required ParticipantId actor,
  }) {
    _salud.assertWritable(petId: petId, actor: actor);
  }

  bool canRead({required PetId petId}) => _salud.canRead(petId: petId);
}

/// INC-4=D — optional prompt after feeding didNotEat; never silent.
class FeedingDidNotEatIncidentPrompt {
  const FeedingDidNotEatIncidentPrompt();

  bool shouldOffer({required FeedingOutcome outcome}) =>
      outcome == FeedingOutcome.didNotEat;

  /// Accepting creates kind `did_not_eat`; declining is a no-op.
  Incident accept({
    required IncidentBook book,
    required IncidentId id,
    required PetId petId,
    required ParticipantId author,
    required DateTime occurredAt,
    IncidentNote? note,
  }) {
    assert(author.value.isNotEmpty, 'pre: author');
    final incident = Incident(
      id: id,
      petId: petId,
      author: author,
      kind: IncidentKindCode.didNotEat,
      occurredAt: occurredAt,
      note: note,
    );
    book.add(incident);
    assert(book.get(id) != null, 'post: incident created');
    return incident;
  }

  void decline() {
    // Explicit no-op: feeding log remains the only record.
  }
}
