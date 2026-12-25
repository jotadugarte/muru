import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

PetProfile _pet({required bool archived}) => PetProfile(
      id: PetId('a'),
      householdId: HouseholdId('h1'),
      species: SpeciesCode('cat'),
      name: 'Luna',
      physique: '',
      ageLabel: '',
      personality: '',
      likes: '',
      fears: '',
      treatsToysFood: '',
      careInstructions: '',
      medicalNotes: '',
      photo: PhotoRef(''),
      archived: archived,
    );

/// REQ-SVC-001 / REQ-SVC-002
void main() {
  group('External services [REQ-SVC-001][REQ-SVC-002]', () {
    test('[REQ-SVC-001] contact fields + outbound booking URL; no in-app booking', () {
      final contacts = ServiceContactBook();
      contacts.add(
        ExternalServiceContact(
          id: ServiceContactId('c1'),
          householdId: HouseholdId('h1'),
          name: 'Dr. Ana',
          role: 'vet',
          phone: '+5068000',
          email: 'ana@vet.example',
          bookingUrl: OutboundBookingUrl('https://vet.example/book'),
        ),
      );
      final c = contacts.get(ServiceContactId('c1'))!;
      expect(c.bookingUrl!.isOutboundOnly, isTrue);
      expect(
        () => contacts.bookInApp(contactId: ServiceContactId('c1')),
        throwsUnsupportedError,
      );
      expect(
        () => OutboundBookingUrl('ftp://bad'),
        throwsArgumentError,
      );
    });

    test('[REQ-SVC-001] optional appointment with pet + notes', () {
      final appts = ServiceAppointmentBook();
      appts.add(
        ServiceAppointment(
          id: ServiceAppointmentId('a1'),
          contactId: ServiceContactId('c1'),
          householdId: HouseholdId('h1'),
          at: DateTime.utc(2026, 12, 20, 15),
          recordedBy: ParticipantId('p1'),
          petId: PetId('a'),
          notes: 'annual checkup',
        ),
      );
      expect(appts.all().single.notes, 'annual checkup');
    });

    test('[REQ-SVC-002] archived pet rejects pet-linked appointment writes', () {
      final roster =
          PetRoster(householdId: HouseholdId('h1'), maxActivePets: 2);
      roster.addActive(_pet(archived: false));
      roster.archive(petId: PetId('a'), actor: ParticipantId('p1'));
      final gate = ServiceWriteGate(roster: roster);
      expect(
        () => gate.assertAppointmentWritable(
          petId: PetId('a'),
          actor: ParticipantId('p1'),
        ),
        throwsA(isA<ArchivedPetHogarWriteException>()),
      );
    });
  });
}
