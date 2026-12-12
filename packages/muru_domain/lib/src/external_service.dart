import 'exceptions.dart';
import 'pet_profile.dart';
import 'value_objects.dart';

class ServiceContactId {
  ServiceContactId(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('ServiceContactId required');
  }
  final String value;
  @override
  bool operator ==(Object other) =>
      other is ServiceContactId && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

class ServiceAppointmentId {
  ServiceAppointmentId(this.value) {
    if (value.trim().isEmpty) {
      throw ArgumentError('ServiceAppointmentId required');
    }
  }
  final String value;
  @override
  bool operator ==(Object other) =>
      other is ServiceAppointmentId && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

/// Outbound booking URL only — never checkout. HF-5=A / REQ-SVC-001
class OutboundBookingUrl {
  OutboundBookingUrl(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('booking URL required');
    final lower = value.toLowerCase();
    if (!(lower.startsWith('http://') || lower.startsWith('https://'))) {
      throw ArgumentError('booking URL must be http(s)');
    }
  }
  final String value;

  /// Opens outside the app; no in-app booking session.
  bool get isOutboundOnly => true;
}

/// Vet/hotel/sitter contact card. REQ-SVC-001
class ExternalServiceContact {
  ExternalServiceContact({
    required this.id,
    required this.householdId,
    required this.name,
    required this.role,
    this.phone,
    this.email,
    this.notes,
    this.bookingUrl,
  }) {
    if (name.trim().isEmpty) throw ArgumentError('contact name required');
    if (role.trim().isEmpty) throw ArgumentError('contact role required');
  }

  final ServiceContactId id;
  final HouseholdId householdId;
  final String name;
  final String role;
  final String? phone;
  final String? email;
  final String? notes;
  final OutboundBookingUrl? bookingUrl;
}

/// Household appointment record — not vendor booking. REQ-SVC-001
class ServiceAppointment {
  ServiceAppointment({
    required this.id,
    required this.contactId,
    required this.householdId,
    required this.at,
    required this.recordedBy,
    this.petId,
    this.notes,
  }) {
    assert(recordedBy.value.isNotEmpty, 'pre: recordedBy');
  }

  final ServiceAppointmentId id;
  final ServiceContactId contactId;
  final HouseholdId householdId;
  final DateTime at;
  final ParticipantId recordedBy;
  final PetId? petId;
  final String? notes;
}

/// Contact aggregate. REQ-SVC-001
class ServiceContactBook {
  final Map<String, ExternalServiceContact> _contacts = {};
  static const int _maxRows = 5000;

  void add(ExternalServiceContact contact) {
    assert(_contacts.length < _maxRows, 'pre: contacts bounded');
    _contacts[contact.id.value] = contact;
    assert(_contacts.containsKey(contact.id.value), 'post: added');
  }

  ExternalServiceContact? get(ServiceContactId id) => _contacts[id.value];

  List<ExternalServiceContact> all() =>
      List.unmodifiable(_contacts.values);

  void delete(ServiceContactId id) {
    _contacts.remove(id.value);
    assert(!_contacts.containsKey(id.value), 'post: deleted');
  }

  /// No booking/checkout APIs exist on this aggregate. REQ-SVC-001
  Never bookInApp({required ServiceContactId contactId}) {
    assert(contactId.value.isNotEmpty, 'pre: contact');
    throw UnsupportedError('In-app booking is forbidden');
  }
}

/// Appointment aggregate. REQ-SVC-001 / REQ-SVC-002
class ServiceAppointmentBook {
  final Map<String, ServiceAppointment> _rows = {};
  static const int _maxRows = 5000;

  void add(ServiceAppointment appointment) {
    assert(_rows.length < _maxRows, 'pre: appointments bounded');
    _rows[appointment.id.value] = appointment;
    assert(_rows.containsKey(appointment.id.value), 'post: added');
  }

  ServiceAppointment? get(ServiceAppointmentId id) => _rows[id.value];

  List<ServiceAppointment> all() => List.unmodifiable(_rows.values);

  void delete(ServiceAppointmentId id) {
    _rows.remove(id.value);
    assert(!_rows.containsKey(id.value), 'post: deleted');
  }
}

/// Archive blocks pet-linked appointment writes. REQ-SVC-002
class ServiceWriteGate {
  ServiceWriteGate({required this.roster});
  final PetRoster roster;

  void assertAppointmentWritable({
    required PetId? petId,
    required ParticipantId actor,
  }) {
    assert(actor.value.isNotEmpty, 'pre: actor');
    if (petId == null) return;
    if (roster.isArchived(petId)) {
      throw ArchivedPetHogarWriteException();
    }
  }
}
