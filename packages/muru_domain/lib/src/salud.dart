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

class ActiveMedication {
  ActiveMedication({
    required this.id,
    required this.petId,
    required this.name,
    required this.doseText,
  });
  final MedicationId id;
  final PetId petId;
  final String name;
  final String doseText;
}

class VaccineRecord {
  VaccineRecord({
    required this.id,
    required this.petId,
    required this.name,
    required this.dueAt,
  });
  final VaccineRecordId id;
  final PetId petId;
  final String name;
  final DateTime dueAt;
}

/// Minimal Salud — records only; never diagnose/change treatments. REQ-SAL-001
class MinimalSaludLedger {
  final Map<String, ActiveMedication> _meds = {};
  final Map<String, VaccineRecord> _vaccines = {};
  static const int _maxRows = 5000;

  void addMedication(ActiveMedication med) {
    assert(_meds.length < _maxRows, 'pre: meds bounded');
    _meds[med.id.value] = med;
  }

  void addVaccine(VaccineRecord vaccine) {
    assert(_vaccines.length < _maxRows, 'pre: vaccines bounded');
    _vaccines[vaccine.id.value] = vaccine;
  }

  List<ActiveMedication> activeMedications(PetId petId) {
    return _meds.values.where((m) => m.petId == petId).toList();
  }

  List<VaccineRecord> upcomingVaccines(PetId petId) {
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
