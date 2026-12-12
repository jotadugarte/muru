import 'package:flutter/material.dart';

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
  CatalogConsoleController get c => widget.controller;

  Future<void> _run(Future<void> Function() action) async {
    await action();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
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
            Text('maxSeats: ${tier.maxSeats}'),
            Text('maxPets: ${tier.maxPets}'),
            Text('maxLocalDocumentBytes: ${tier.maxLocalDocumentBytes}'),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () => setState(() => tier.maxSeats += 1),
                  child: Text('Inc seats ${tier.id}'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => setState(() => tier.maxPets += 1),
                  child: Text('Inc pets ${tier.id}'),
                ),
              ],
            ),
            ElevatedButton(
              onPressed: () => _run(() => c.saveTier(tier)),
              child: Text('Save ${tier.id}'),
            ),
          ],
        ),
      ),
    );
  }
}
