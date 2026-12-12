import 'calendar_event.dart';
import 'exceptions.dart';
import 'lab_result.dart';
import 'value_objects.dart';

/// SC-5=A / REQ-SAL-004 — wire values match SPEC (`diagnosis_record`).
enum ClinicalNoteLabel {
  note('note'),
  diagnosisRecord('diagnosis_record'),
  procedure('procedure');

  const ClinicalNoteLabel(this.wire);
  final String wire;

  static ClinicalNoteLabel fromWire(String raw) {
    for (final label in ClinicalNoteLabel.values) {
      if (label.wire == raw || label.name == raw) return label;
    }
    throw ArgumentError('Unknown ClinicalNoteLabel: $raw');
  }
}

class ClinicalNoteId {
  ClinicalNoteId(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('ClinicalNoteId required');
  }
  final String value;
  @override
  bool operator ==(Object other) =>
      other is ClinicalNoteId && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

class ClinicalNote {
  ClinicalNote({
    required this.id,
    required this.petId,
    required this.author,
    required this.label,
    required this.body,
    required this.recordedAt,
    this.title,
    this.linkedEventId,
    this.linkedLabResultId,
  }) {
    assert(author.value.isNotEmpty, 'pre: author Participante');
    assert(body.trim().isNotEmpty, 'pre: body');
  }

  final ClinicalNoteId id;
  final PetId petId;
  final ParticipantId author;
  final ClinicalNoteLabel label;
  final String body;
  final DateTime recordedAt;
  final String? title;
  final CalendarEventId? linkedEventId;
  final LabResultId? linkedLabResultId;
}

/// Human-authored clinical records only. REQ-SAL-004
class ClinicalNoteBook {
  final Map<String, ClinicalNote> _notes = {};
  static const int _maxRows = 5000;

  void add(ClinicalNote note) {
    assert(_notes.length < _maxRows, 'pre: notes bounded');
    _notes[note.id.value] = note;
    assert(_notes.containsKey(note.id.value), 'post: added');
  }

  List<ClinicalNote> forPet(PetId petId) =>
      _notes.values.where((n) => n.petId == petId).toList();

  ClinicalNote? get(ClinicalNoteId id) => _notes[id.value];

  Never autoDiagnose({required PetId petId, required String text}) {
    assert(petId.value.isNotEmpty, 'pre: pet');
    throw SaludGuardrailException('App must never auto-generate a diagnosis');
  }
}
