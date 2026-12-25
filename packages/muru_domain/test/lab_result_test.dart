import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-SAL-005 — structured labs; no interpretation
void main() {
  group('LabResult [REQ-SAL-005]', () {
    test('[REQ-SAL-005] stores header and text analytes with optional health attachment', () {
      final book = LabResultBook();
      book.add(
        LabResult(
          id: LabResultId('lab1'),
          petId: PetId('a'),
          title: 'CBC',
          recordedAt: DateTime.utc(2026, 11, 15),
          clinic: 'Vet Norte',
          analytes: [
            LabAnalyte(name: 'WBC', valueText: '10.2', unitText: '10^3/uL'),
            LabAnalyte(
              name: 'HGB',
              valueText: '14',
              unitText: 'g/dL',
              note: 'ok',
            ),
          ],
          attachmentId: DocumentId('doc-health-1'),
        ),
      );
      final lab = book.forPet(PetId('a')).single;
      expect(lab.clinic, 'Vet Norte');
      expect(lab.analytes.length, 2);
      expect(lab.analytes.first.valueText, '10.2');
      expect(lab.attachmentId?.value, 'doc-health-1');
    });

    test('[REQ-SAL-005] refuses high/low interpretation', () {
      final book = LabResultBook();
      book.add(
        LabResult(
          id: LabResultId('lab1'),
          petId: PetId('a'),
          title: 'Chem',
          recordedAt: DateTime.utc(2026, 11, 15),
          analytes: [
            LabAnalyte(name: 'ALT', valueText: '80', unitText: 'U/L'),
          ],
        ),
      );
      expect(
        () => book.interpretHighLow(id: LabResultId('lab1')),
        throwsA(isA<SaludGuardrailException>()),
      );
    });
  });
}
