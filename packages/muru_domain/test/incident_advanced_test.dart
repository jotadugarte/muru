import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-INC-002 — advanced optional fields (INC-1=AB)
void main() {
  group('Incident advanced [REQ-INC-002]', () {
    test('[REQ-INC-002] core save valid without severity/duration/photo', () {
      final book = IncidentBook();
      book.add(
        Incident(
          id: IncidentId('i1'),
          petId: PetId('a'),
          author: ParticipantId('p1'),
          kind: IncidentKindCode.lethargy,
          occurredAt: DateTime.utc(2026, 12, 11),
        ),
      );
      final row = book.get(IncidentId('i1'))!;
      expect(row.severity, isNull);
      expect(row.durationMinutes, isNull);
      expect(row.durationText, isNull);
      expect(row.photoDocumentId, isNull);
    });

    test('[REQ-DOC-005] optional severity, duration minutes+text, photo DocumentId', () {
      final book = IncidentBook();
      book.add(
        Incident(
          id: IncidentId('i2'),
          petId: PetId('a'),
          author: ParticipantId('p1'),
          kind: IncidentKindCode.diarrhea,
          occurredAt: DateTime.utc(2026, 12, 11),
          severity: IncidentSeverity.moderate,
          durationMinutes: 30,
          durationText: 'half hour',
          photoDocumentId: DocumentId('doc-1'),
        ),
      );
      final row = book.get(IncidentId('i2'))!;
      expect(row.severity!.wire, 'moderate');
      expect(IncidentSeverity.fromWire('severe'), IncidentSeverity.severe);
      expect(row.durationMinutes, 30);
      expect(row.durationText, 'half hour');
      expect(row.photoDocumentId!.value, 'doc-1');
    });
  });
}
