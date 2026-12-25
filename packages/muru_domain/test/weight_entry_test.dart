import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-SAL-003 — weight + preferred-unit chart; no ideal advice
void main() {
  group('WeightEntry [REQ-SAL-003]', () {
    test('[REQ-SAL-003] chart series converts mixed units to preferred', () {
      final chart = WeightChartService(preferredUnit: WeightUnit.kg);
      chart.add(
        WeightEntry(
          id: WeightEntryId('w1'),
          petId: PetId('a'),
          amount: WeightAmount(value: 5, unit: WeightUnit.kg),
          recordedAt: DateTime.utc(2026, 1, 1),
        ),
      );
      chart.add(
        WeightEntry(
          id: WeightEntryId('w2'),
          petId: PetId('a'),
          amount: WeightAmount(value: 11.023113109, unit: WeightUnit.lb),
          recordedAt: DateTime.utc(2026, 2, 1),
        ),
      );
      final series = chart.seriesFor(PetId('a'));
      expect(series.length, 2);
      expect(series.every((p) => p.amount.unit == WeightUnit.kg), isTrue);
      expect(series.first.amount.value, closeTo(5, 0.01));
      expect(series.last.amount.value, closeTo(5, 0.01));
    });

    test('[REQ-SAL-003] refuses ideal-weight advice', () {
      final chart = WeightChartService(preferredUnit: WeightUnit.lb);
      expect(
        () => chart.idealWeightAdvice(petId: PetId('a')),
        throwsA(isA<SaludGuardrailException>()),
      );
    });
  });
}
