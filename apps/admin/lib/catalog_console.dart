import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'admin_api.dart';

/// Catalog editor MVP (no audit / RBAC screens). REQ-ADMIN-001 / PAY-1b=A
class CatalogConsoleController {
  CatalogConsoleController({required this.api});

  final AdminApiClient api;
  String? token;
  String status = 'logged-out';
  List<AdminTierDraft> tiers = [];

  Future<void> login({required String email, required String password}) async {
    try {
      token = await api.login(email: email, password: password);
      tiers = await api.fetchCatalog();
      status = 'logged-in';
    } catch (_) {
      token = null;
      status = 'login-failed';
    }
  }

  Future<void> saveTier(AdminTierDraft tier) async {
    assert(token != null, 'pre: authenticated');
    try {
      await api.saveTier(tier, token: token!);
      tiers = await api.fetchCatalog();
      status = 'saved-${tier.id}';
    } catch (_) {
      status = 'save-failed';
    }
  }
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key, required this.controller});
  final CatalogConsoleController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Müru Admin',
      home: CatalogConsolePage(controller: controller),
    );
  }
}

class CatalogConsolePage extends StatefulWidget {
  const CatalogConsolePage({super.key, required this.controller});
  final CatalogConsoleController controller;

  @override
  State<CatalogConsolePage> createState() => _CatalogConsolePageState();
}

class _CatalogConsolePageState extends State<CatalogConsolePage> {
  final _email = TextEditingController(text: 'ops@muru.test');
  final _password = TextEditingController();
  final Map<String, TextEditingController> _seats = {};
  final Map<String, TextEditingController> _pets = {};
  final Map<String, TextEditingController> _bytes = {};
  final Map<String, TextEditingController> _fileSize = {};
  final Map<String, TextEditingController> _paceFiles = {};
  final Map<String, TextEditingController> _paceWindow = {};
  CatalogConsoleController get c => widget.controller;

  Future<void> _run(Future<void> Function() action) async {
    await action();
    if (mounted) setState(() {});
  }

  void _syncEditors() {
    for (final tier in c.tiers) {
      _seats.putIfAbsent(tier.id, TextEditingController.new).text =
          '${tier.maxSeats}';
      _pets.putIfAbsent(tier.id, TextEditingController.new).text =
          '${tier.maxPets}';
      _bytes.putIfAbsent(tier.id, TextEditingController.new).text =
          '${tier.maxLocalDocumentBytes}';
      _fileSize.putIfAbsent(tier.id, TextEditingController.new).text =
          '${tier.maxFileSizeBytes}';
      _paceFiles.putIfAbsent(tier.id, TextEditingController.new).text =
          '${tier.uploadPaceFiles}';
      _paceWindow.putIfAbsent(tier.id, TextEditingController.new).text =
          '${tier.uploadPaceWindowMinutes}';
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    for (final c in _seats.values) {
      c.dispose();
    }
    for (final c in _pets.values) {
      c.dispose();
    }
    for (final c in _bytes.values) {
      c.dispose();
    }
    for (final c in _fileSize.values) {
      c.dispose();
    }
    for (final c in _paceFiles.values) {
      c.dispose();
    }
    for (final c in _paceWindow.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (c.token != null) _syncEditors();
    return Scaffold(
      appBar: AppBar(title: const Text('Müru plan catalog admin')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Status: ${c.status}'),
          if (c.token == null) ...[
            TextField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            TextField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
            ElevatedButton(
              onPressed: () => _run(
                () => c.login(
                  email: _email.text,
                  password: _password.text,
                ),
              ),
              child: const Text('Login'),
            ),
          ] else ...[
            for (final tier in c.tiers) _tierEditor(tier),
          ],
        ],
      ),
    );
  }

  Widget _tierEditor(AdminTierDraft tier) {
    return Card(
      key: ValueKey(tier.id),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tier.id, style: Theme.of(context).textTheme.titleMedium),
            ..._tierFlags(tier),
            ..._tierQuotaFields(tier),
            ElevatedButton(
              onPressed: () => _run(() => c.saveTier(tier)),
              child: Text('Save ${tier.id}'),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _tierFlags(AdminTierDraft tier) {
    return [
      SwitchListTile(
        title: const Text('ai'),
        value: tier.ai,
        onChanged: (v) => setState(() => tier.ai = v),
      ),
      SwitchListTile(
        title: const Text('plusPermissions'),
        value: tier.plusPermissions,
        onChanged: (v) => setState(() => tier.plusPermissions = v),
      ),
    ];
  }

  List<Widget> _tierQuotaFields(AdminTierDraft tier) {
    return [
      _intField(_seats[tier.id], 'maxSeats', (n) => tier.maxSeats = n),
      _intField(_pets[tier.id], 'maxPets', (n) => tier.maxPets = n),
      _intField(
        _bytes[tier.id],
        'maxLocalDocumentBytes',
        (n) => tier.maxLocalDocumentBytes = n,
      ),
      _intField(
        _fileSize[tier.id],
        'maxFileSizeBytes',
        (n) => tier.maxFileSizeBytes = n,
      ),
      _intField(
        _paceFiles[tier.id],
        'uploadPaceFiles',
        (n) => tier.uploadPaceFiles = n,
      ),
      _intField(
        _paceWindow[tier.id],
        'uploadPaceWindowMinutes',
        (n) => tier.uploadPaceWindowMinutes = n,
      ),
    ];
  }

  Widget _intField(
    TextEditingController? controller,
    String label,
    void Function(int n) apply,
  ) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(labelText: label),
      onChanged: (v) {
        final n = int.tryParse(v);
        if (n != null) apply(n);
      },
    );
  }
}
