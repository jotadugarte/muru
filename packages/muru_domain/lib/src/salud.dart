import 'exceptions.dart';
import 'value_objects.dart';

class MedicationId {
  MedicationId(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('MedicationId required');
  }
  final String value;
  @override
  bool operator ==(Object other) => other is MedicationId && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

class VaccineRecordId {
  VaccineRecordId(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('VaccineRecordId required');
  }
  final String value;
  @override
  bool operator ==(Object other) =>
      other is VaccineRecordId && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

/// SC-6=A / REQ-SAL-002
enum MedicationStatus { active, suspended, completed }

/// SC-6=A / REQ-SAL-002
enum VaccineStatus { scheduled, applied, skipped }

class ActiveMedication {
  ActiveMedication({
    required this.id,
    required this.petId,
    required this.name,
    required this.doseText,
    this.status = MedicationStatus.active,
    this.startedAt,
    this.endedAt,
    this.note,
  });
  final MedicationId id;
  final PetId petId;
  final String name;
  final String doseText;
  final MedicationStatus status;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final String? note;
}

class VaccineRecord {
  VaccineRecord({
    required this.id,
    required this.petId,
    required this.name,
    required this.dueAt,
    this.status = VaccineStatus.scheduled,
    this.appliedAt,
  });
  final VaccineRecordId id;
  final PetId petId;
  final String name;
  final DateTime dueAt;
  final VaccineStatus status;
  final DateTime? appliedAt;
}

/// Minimal Salud — records only; never diagnose/change treatments. REQ-SAL-001/002
class MinimalSaludLedger {
  final Map<String, ActiveMedication> _meds = {};
  final Map<String, VaccineRecord> _vaccines = {};
  static const int _maxRows = 5000;

  void addMedication(ActiveMedication med) {
    assert(_meds.length < _maxRows, 'pre: meds bounded');
    _meds[med.id.value] = med;
    assert(_meds.containsKey(med.id.value), 'post: med added');
  }

  void addVaccine(VaccineRecord vaccine) {
    assert(_vaccines.length < _maxRows, 'pre: vaccines bounded');
    _vaccines[vaccine.id.value] = vaccine;
    assert(_vaccines.containsKey(vaccine.id.value), 'post: vaccine added');
  }

  List<ActiveMedication> activeMedications(PetId petId) {
    return _meds.values
        .where((m) => m.petId == petId && m.status == MedicationStatus.active)
        .toList();
  }

  List<VaccineRecord> upcomingVaccines(PetId petId) {
    return _vaccines.values
        .where((v) => v.petId == petId && v.status == VaccineStatus.scheduled)
        .toList();
  }

  List<ActiveMedication> medicationHistory(PetId petId) {
    return _meds.values.where((m) => m.petId == petId).toList();
  }

  List<VaccineRecord> vaccineHistory(PetId petId) {
    return _vaccines.values.where((v) => v.petId == petId).toList();
  }

  Never diagnose({required PetId petId, required String diagnosis}) {
    assert(petId.value.isNotEmpty, 'pre: pet');
    throw SaludGuardrailException('App must never diagnose');
  }

  Never changeTreatment({
    required PetId petId,
    required MedicationId medicationId,
    required String newDose,
  }) {
    assert(petId.value.isNotEmpty, 'pre: pet');
    throw SaludGuardrailException('App must never change treatments');
  }
}
