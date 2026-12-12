import 'exceptions.dart';
import 'value_objects.dart';

/// SC-3=A / REQ-SAL-003
enum WeightUnit { kg, lb }

class WeightEntryId {
  WeightEntryId(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('WeightEntryId required');
  }
  final String value;
  @override
  bool operator ==(Object other) =>
      other is WeightEntryId && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

class WeightAmount {
  WeightAmount({required this.value, this.unit = WeightUnit.kg}) {
    if (value <= 0) throw ArgumentError('weight > 0');
  }
  final double value;
  final WeightUnit unit;

  /// Converts to [target] using fixed kg↔lb factors (no ideal-weight advice).
  WeightAmount convertTo(WeightUnit target) {
    if (unit == target) return this;
    if (unit == WeightUnit.kg && target == WeightUnit.lb) {
      return WeightAmount(value: value * 2.2046226218, unit: WeightUnit.lb);
    }
    return WeightAmount(value: value / 2.2046226218, unit: WeightUnit.kg);
  }
}

class WeightEntry {
  WeightEntry({
    required this.id,
    required this.petId,
    required this.amount,
    required this.recordedAt,
  });
  final WeightEntryId id;
  final PetId petId;
  final WeightAmount amount;
  final DateTime recordedAt;
}

class WeightChartPoint {
  WeightChartPoint({required this.at, required this.amount});
  final DateTime at;
  final WeightAmount amount;
}

/// Builds preferred-unit chart series; never advises ideal weight. REQ-SAL-003
class WeightChartService {
  WeightChartService({required this.preferredUnit});
  final WeightUnit preferredUnit;
  final Map<String, WeightEntry> _entries = {};
  static const int _maxRows = 5000;

  void add(WeightEntry entry) {
    assert(_entries.length < _maxRows, 'pre: weight rows bounded');
    _entries[entry.id.value] = entry;
    assert(_entries.containsKey(entry.id.value), 'post: added');
  }

  List<WeightEntry> forPet(PetId petId) =>
      _entries.values.where((e) => e.petId == petId).toList();

  List<WeightChartPoint> seriesFor(PetId petId) {
    final points = forPet(petId)
        .map(
          (e) => WeightChartPoint(
            at: e.recordedAt,
            amount: e.amount.convertTo(preferredUnit),
          ),
        )
        .toList()
      ..sort((a, b) => a.at.compareTo(b.at));
    return points;
  }

  /// Ideal-weight advice is out of scope (SC-3=A).
  Never idealWeightAdvice({required PetId petId}) {
    assert(petId.value.isNotEmpty, 'pre: pet');
    throw SaludGuardrailException('App must never advise ideal weight');
  }
}
