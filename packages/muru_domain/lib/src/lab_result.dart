import 'exceptions.dart';
import 'local_document.dart';
import 'value_objects.dart';

class LabResultId {
  LabResultId(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('LabResultId required');
  }
  final String value;
  @override
  bool operator ==(Object other) => other is LabResultId && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

/// SC-4=A / REQ-SAL-005 — name/value/unit as text; no interpretation.
class LabAnalyte {
  LabAnalyte({
    required this.name,
    required this.valueText,
    required this.unitText,
    this.note,
  }) {
    if (name.trim().isEmpty) throw ArgumentError('analyte name');
  }
  final String name;
  final String valueText;
  final String unitText;
  final String? note;
}

class LabResult {
  LabResult({
    required this.id,
    required this.petId,
    required this.title,
    required this.recordedAt,
    required List<LabAnalyte> analytes,
    this.clinic,
    this.attachmentId,
    this.attachmentMissing = false,
  }) : analytes = List.unmodifiable(analytes) {
    assert(title.trim().isNotEmpty, 'pre: title');
    assert(analytes.length <= 500, 'pre: analytes bounded');
  }

  final LabResultId id;
  final PetId petId;
  final String title;
  final DateTime recordedAt;
  final String? clinic;
  final List<LabAnalyte> analytes;
  final DocumentId? attachmentId;
  final bool attachmentMissing;

  LabResult withoutAttachment() => LabResult(
        id: id,
        petId: petId,
        title: title,
        recordedAt: recordedAt,
        analytes: analytes,
        clinic: clinic,
        attachmentId: null,
        attachmentMissing: true,
      );
}

/// Structured lab panels; records only. REQ-SAL-005
class LabResultBook {
  final Map<String, LabResult> _labs = {};
  static const int _maxRows = 5000;

  void add(LabResult lab) {
    assert(_labs.length < _maxRows, 'pre: labs bounded');
    _labs[lab.id.value] = lab;
    assert(_labs.containsKey(lab.id.value), 'post: added');
  }

  List<LabResult> forPet(PetId petId) =>
      _labs.values.where((l) => l.petId == petId).toList();

  LabResult? get(LabResultId id) => _labs[id.value];

  List<LabResult> get all {
    final out = <LabResult>[];
    const max = 5000;
    var n = 0;
    for (final lab in _labs.values) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      out.add(lab);
    }
    return out;
  }

  /// OS-FC-8=A — keep lab row; mark missing attachment.
  void markAttachmentMissing(DocumentId documentId) {
    assert(documentId.value.isNotEmpty, 'pre: document id');
    const max = 5000;
    var n = 0;
    for (final lab in _labs.values.toList()) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      if (lab.attachmentId == documentId) {
        _labs[lab.id.value] = lab.withoutAttachment();
      }
      n++;
    }
  }

  /// App never interprets high/low (SC-4=A).
  Never interpretHighLow({required LabResultId id}) {
    assert(id.value.isNotEmpty, 'pre: id');
    throw SaludGuardrailException('App must never interpret lab results');
  }
}
