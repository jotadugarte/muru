import 'package:flutter/material.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';
import 'package:muru_auth/muru_auth.dart';

/// Non-layout external services controller. REQ-SVC-001/002
class ServicesController {
  ServicesController({
    required this.repo,
    required this.actor,
  });

  final CimientosRepository repo;
  final ParticipantId actor;
  final ServiceContactBook contacts = ServiceContactBook();
  final ServiceAppointmentBook appointments = ServiceAppointmentBook();
  String? status;
  String? lastOutboundUrl;

  Future<void> ensureHousehold() async {
    final existing = await repo.getHousehold(HouseholdId('h-svc'));
    if (existing == null) {
      await repo.createHouseholdWithOwner(
        userId: UserId('u-svc'),
        email: EmailAddress('svc@muru.app'),
        householdId: HouseholdId('h-svc'),
        participantId: ParticipantId('p-svc'),
      passwordHash: CaregiverPasswordHasher().hash('demo-password'),
    );
    }
    status = 'household-ready';
  }

  Future<void> saveContact() async {
    final contact = ExternalServiceContact(
      id: ServiceContactId('c-ui-1'),
      householdId: HouseholdId('h-svc'),
      name: 'Dr. Ana',
      role: 'vet',
      phone: '+5068000',
      bookingUrl: OutboundBookingUrl('https://vet.example/book'),
    );
    contacts.add(contact);
    await repo.saveServiceContact(
      contact,
      writtenAt: DateTime.utc(2026, 12, 12),
    );
    status = 'contact-saved';
  }

  void openBookingUrl() {
    final contact = contacts.get(ServiceContactId('c-ui-1'));
    if (contact?.bookingUrl == null) {
      status = 'no-booking-url';
      return;
    }
    lastOutboundUrl = contact!.bookingUrl!.value;
    status = 'opened-outbound-url';
  }

  Future<void> saveAppointment() async {
    final appt = ServiceAppointment(
      id: ServiceAppointmentId('a-ui-1'),
      contactId: ServiceContactId('c-ui-1'),
      householdId: HouseholdId('h-svc'),
      at: DateTime.utc(2026, 12, 20),
      recordedBy: actor,
      notes: 'checkup',
    );
    appointments.add(appt);
    await repo.saveServiceAppointment(
      appt,
      writtenAt: DateTime.utc(2026, 12, 12),
    );
    status = 'appointment-saved';
  }

  void attemptInAppBooking() {
    try {
      contacts.bookInApp(contactId: ServiceContactId('c-ui-1'));
    } on UnsupportedError {
      status = 'no-marketplace';
    }
  }
}

class ServicesHome extends StatelessWidget {
  const ServicesHome({super.key, required this.controller});
  final ServicesController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitleServices)),
      body: ListView(
        children: [
          Text(l10n.servicesNoMarketplaceCopy),
          FilledButton(
            onPressed: () async {
              await controller.ensureHousehold();
              (context as Element).markNeedsBuild();
            },
            child: Text(l10n.openHousehold),
          ),
          FilledButton(
            onPressed: () async {
              await controller.saveContact();
              (context as Element).markNeedsBuild();
            },
            child: Text(l10n.saveServiceContact),
          ),
          FilledButton(
            onPressed: () {
              controller.openBookingUrl();
              (context as Element).markNeedsBuild();
            },
            child: Text(l10n.openBookingUrl),
          ),
          FilledButton(
            onPressed: () async {
              await controller.saveAppointment();
              (context as Element).markNeedsBuild();
            },
            child: Text(l10n.saveServiceAppointment),
          ),
          FilledButton(
            onPressed: () {
              controller.attemptInAppBooking();
              (context as Element).markNeedsBuild();
            },
            child: Text(l10n.attemptInAppBooking),
          ),
          if (controller.status != null) Text(controller.status!),
        ],
      ),
    );
  }
}
