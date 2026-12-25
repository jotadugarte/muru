import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-HIST-001 / REQ-HIST-002
void main() {
  group('History feed [REQ-HIST-001][REQ-HIST-002]', () {
    test('[REQ-HIST-001] default aggregates day-to-day sources with attribution', () {
      final feed = HouseholdHistoryFeed(
        feedingLogs: [
          FeedingLog(
            scheduleId: FeedingScheduleId('s1'),
            petId: PetId('a'),
            outcome: FeedingOutcome.ateAll,
            completedBy: ParticipantId('p1'),
            at: DateTime.utc(2026, 12, 12, 8),
          ),
        ],
        incidents: [
          Incident(
            id: IncidentId('i1'),
            petId: PetId('a'),
            author: ParticipantId('p2'),
            kind: IncidentKindCode.vomit,
            occurredAt: DateTime.utc(2026, 12, 12, 9),
          ),
        ],
        completedCalendar: [
          CalendarEvent(
            id: CalendarEventId('e1'),
            householdId: HouseholdId('h1'),
            petId: PetId('a'),
            kind: EventKind.vet,
            title: 'Vet',
            startsAt: DateTime.utc(2026, 12, 12, 7),
            status: CalendarEventStatus.done,
          ),
        ],
        careTaskCompletions: [
          CareTaskCompletion(
            id: CareTaskCompletionId('c1'),
            taskId: CareTaskId('t1'),
            petId: PetId('a'),
            completedBy: ParticipantId('p1'),
            at: DateTime.utc(2026, 12, 12, 10),
          ),
        ],
        calendarActor: ParticipantId('p1'),
      );
      final rows = feed.dayToDay();
      expect(rows.length, 4);
      expect(
        rows.map((e) => e.sourceKind),
        isNot(contains(HistorySourceKind.clinicalNote)),
      );
      expect(
        rows.firstWhere((e) => e.sourceKind == HistorySourceKind.incident).author
            .value,
        'p2',
      );
    });

    test('[REQ-HIST-002] opt-in clinical filter returns ClinicalNote notes only', () {
      final feed = HouseholdHistoryFeed(
        incidents: [
          Incident(
            id: IncidentId('i1'),
            petId: PetId('a'),
            author: ParticipantId('p1'),
            kind: IncidentKindCode.cough,
            occurredAt: DateTime.utc(2026, 12, 12),
          ),
        ],
        clinicalNotes: [
          ClinicalNote(
            id: ClinicalNoteId('n1'),
            petId: PetId('a'),
            author: ParticipantId('p1'),
            label: ClinicalNoteLabel.note,
            body: 'observed limp',
            recordedAt: DateTime.utc(2026, 12, 11),
          ),
        ],
      );
      expect(feed.dayToDay().length, 1);
      final clinical = feed.clinicalNotesOnly();
      expect(clinical.length, 1);
      expect(clinical.single.sourceKind, HistorySourceKind.clinicalNote);
      expect(clinical.single.notes, 'observed limp');
    });

    test('[REQ-HIST-002] clinical shortcuts are navigation hooks not feed dumps', () {
      const shortcuts = HistoryClinicalShortcuts();
      expect(shortcuts.weightRoute, 'salud/weight');
      expect(shortcuts.labsRoute, 'salud/labs');
      final feed = HouseholdHistoryFeed();
      expect(feed.dayToDay(), isEmpty);
    });

    test('[REQ-HIST-001] archived-pet past events remain visible in feed', () {
      final feed = HouseholdHistoryFeed(
        careTaskCompletions: [
          CareTaskCompletion(
            id: CareTaskCompletionId('c-arch'),
            taskId: CareTaskId('t1'),
            petId: PetId('archived-pet'),
            completedBy: ParticipantId('p1'),
            at: DateTime.utc(2026, 11, 1),
          ),
        ],
      );
      expect(feed.dayToDay().single.petId!.value, 'archived-pet');
    });

    test('[REQ-HIST-001] expense records appear in default History feed', () {
      final feed = HouseholdHistoryFeed(
        expenses: [
          Expense(
            id: ExpenseId('e1'),
            householdId: HouseholdId('h1'),
            principal: MoneyAmount(amount: 10, currency: 'CRC'),
            shares: [
              ExpenseShare(participantId: ParticipantId('p1'), amount: 10),
            ],
            category: ExpenseCategory('food'),
            recordedBy: ParticipantId('p1'),
            occurredAt: DateTime.utc(2026, 12, 12),
          ),
        ],
      );
      final row = feed.dayToDay().single;
      expect(row.sourceKind, HistorySourceKind.expense);
      expect(row.author.value, 'p1');
    });
  });
}
