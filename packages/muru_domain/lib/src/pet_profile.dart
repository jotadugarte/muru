import 'exceptions.dart';
import 'value_objects.dart';
import 'weight_entry.dart';

/// Device-local photo path — not object storage (FC-2=B). REQ-PET-002
/// Empty path means no photo yet (sync must not invent a sentinel).
class PhotoRef {
  PhotoRef(this.path);
  final String path;
}

/// Full docx pet profile (PP-4=A). REQ-PET-002
class PetProfile {
  PetProfile({
    required this.id,
    required this.householdId,
    required this.species,
    required this.name,
    required this.physique,
    required this.ageLabel,
    required this.personality,
    required this.likes,
    required this.fears,
    required this.treatsToysFood,
    required this.careInstructions,
    required this.medicalNotes,
    required this.photo,
    required this.archived,
    this.preferredWeightUnit = WeightUnit.kg,
  }) {
    assert(id.value.isNotEmpty, 'pre: pet id');
    assert(householdId.value.isNotEmpty, 'pre: household');
  }

  final PetId id;
  final HouseholdId householdId;
  final SpeciesCode species;
  final String name;
  final String physique;
  final String ageLabel;
  final String personality;
  final String likes;
  final String fears;
  final String treatsToysFood;
  final String careInstructions;
  final String medicalNotes;
  final PhotoRef photo;
  final bool archived;
  final WeightUnit preferredWeightUnit;

  /// Breed is intentionally absent from the model (PP-4=A).
  bool get hasBreedField => false;

  PetProfile copyWith({bool? archived, WeightUnit? preferredWeightUnit}) {
    return PetProfile(
      id: id,
      householdId: householdId,
      species: species,
      name: name,
      physique: physique,
      ageLabel: ageLabel,
      personality: personality,
      likes: likes,
      fears: fears,
      treatsToysFood: treatsToysFood,
      careInstructions: careInstructions,
      medicalNotes: medicalNotes,
      photo: photo,
      archived: archived ?? this.archived,
      preferredWeightUnit: preferredWeightUnit ?? this.preferredWeightUnit,
    );
  }
}

/// Active/archived roster with plan pet quota (PP-3=A, PP-10). REQ-PET-003
class PetRoster {
  PetRoster({
    required this.householdId,
    required int maxActivePets,
  }) : _maxActivePets = maxActivePets {
    if (maxActivePets < 1) throw ArgumentError('maxActivePets >= 1');
  }

  final HouseholdId householdId;
  int _maxActivePets;
  final Map<String, PetProfile> _pets = {};
  static const int _maxPets = 1000;

  int get activeCount =>
      _pets.values.where((p) => !p.archived).length;

  int get maxActivePets => _maxActivePets;

  bool contains(PetId id) => _pets.containsKey(id.value);

  bool isArchived(PetId id) {
    final p = _pets[id.value];
    if (p == null) throw ArgumentError('Pet not found');
    return p.archived;
  }

  void addActive(PetProfile pet) {
    assert(_pets.length < _maxPets, 'pre: pets bounded');
    if (pet.householdId.value != householdId.value) {
      throw ArgumentError('Pet household mismatch');
    }
    if (pet.archived) throw ArgumentError('addActive expects non-archived');
    if (activeCount >= _maxActivePets) {
      throw PetQuotaExceededException();
    }
    _pets[pet.id.value] = pet;
    assert(contains(pet.id), 'post: added');
  }

  /// Load an existing row (active or archived) without quota checks. REQ-PET-003
  void seedExisting(PetProfile pet) {
    assert(_pets.length < _maxPets, 'pre: pets bounded');
    if (pet.householdId.value != householdId.value) {
      throw ArgumentError('Pet household mismatch');
    }
    _pets[pet.id.value] = pet;
    assert(contains(pet.id), 'post: seeded');
  }

  /// Any Participante may archive (PP-10 archivo=todos). Never hard-deletes.
  void archive({required PetId petId, required ParticipantId actor}) {
    assert(actor.value.isNotEmpty, 'pre: actor');
    final pet = _require(petId);
    _pets[petId.value] = pet.copyWith(archived: true);
    assert(isArchived(petId), 'post: archived');
    assert(contains(petId), 'post: still present');
  }

  void restore({required PetId petId, required ParticipantId actor}) {
    assert(actor.value.isNotEmpty, 'pre: actor');
    final pet = _require(petId);
    if (!pet.archived) return;
    if (activeCount >= _maxActivePets) {
      throw PetQuotaExceededException();
    }
    _pets[petId.value] = pet.copyWith(archived: false);
    assert(!isArchived(petId), 'post: restored');
  }

  /// PP-3=A chooser: keep listed actives; archive the rest; set new quota.
  void applyDowngradeChooser({
    required List<PetId> keepActive,
    required int newMaxActivePets,
    required ParticipantId actor,
  }) {
    assert(actor.value.isNotEmpty, 'pre: actor');
    if (newMaxActivePets < 1) throw ArgumentError('newMaxActivePets >= 1');
    if (keepActive.length > newMaxActivePets) {
      throw PetQuotaExceededException();
    }
    for (final id in keepActive) {
      _require(id);
    }
    final keep = {for (final id in keepActive) id.value};
    for (final entry in _pets.entries.toList()) {
      final shouldKeep = keep.contains(entry.key);
      _pets[entry.key] = entry.value.copyWith(archived: !shouldKeep);
    }
    _maxActivePets = newMaxActivePets;
    assert(activeCount <= _maxActivePets, 'post: within quota');
  }

  PetProfile _require(PetId id) {
    final pet = _pets[id.value];
    if (pet == null) throw ArgumentError('Pet not found');
    return pet;
  }
}
