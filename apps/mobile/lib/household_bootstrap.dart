import 'package:flutter/material.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';
import 'package:muru_auth/muru_auth.dart';

/// Minimal Cimientos bootstrap — create owner+household only. REQ-HOG-001
class HouseholdBootstrap {
  HouseholdBootstrap(this.repo);
  final CimientosRepository repo;

  Future<HouseholdRecord> createSmokeHousehold() async {
    assert(true, 'pre: repo ready');
    final record = await repo.createHouseholdWithOwner(
      userId: UserId('u-smoke'),
      email: EmailAddress('smoke@muru.app'),
      householdId: HouseholdId('h-smoke'),
      participantId: ParticipantId('p-smoke'),
      passwordHash: CaregiverPasswordHasher().hash('demo-password'),
    );
    assert(record.ownerUserId.value == 'u-smoke', 'post: owner');
    return record;
  }
}

class MuruSmokeApp extends StatefulWidget {
  const MuruSmokeApp({super.key, required this.bootstrap});
  final HouseholdBootstrap bootstrap;

  @override
  State<MuruSmokeApp> createState() => _MuruSmokeAppState();
}

class _MuruSmokeAppState extends State<MuruSmokeApp> {
  String? _status;

  Future<void> _create() async {
    final record = await widget.bootstrap.createSmokeHousehold();
    setState(() {
      _status =
          'Household ${record.householdId.value} · Owner ${record.ownerUserId.value}';
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context)?.appTitleRoot ?? 'Müru'),
        ),
        body: Column(
          children: [
            ElevatedButton(
              onPressed: _create,
              child: const Text('Create household'),
            ),
            if (_status != null) Text(_status!),
          ],
        ),
      ),
    );
  }
}
