import 'package:flutter/material.dart';

import 'household_web_zip.dart';

/// Household web Documents/ZIP screen. REQ-DOC-003 / REQ-WEB-001
class HouseholdWebDocumentsHome extends StatefulWidget {
  const HouseholdWebDocumentsHome({super.key, required this.zip});

  final HouseholdWebZipExporter zip;

  @override
  State<HouseholdWebDocumentsHome> createState() =>
      _HouseholdWebDocumentsHomeState();
}

class _HouseholdWebDocumentsHomeState extends State<HouseholdWebDocumentsHome> {
  String? status;

  Future<void> _export() async {
    final bytes = await widget.zip.exportHousehold();
    setState(() {
      if (bytes == null) {
        status = widget.zip.error ?? 'No documents to export';
        return;
      }
      status = 'zip-ready';
    });
    assert(status != null, 'post: zip status');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Documentos')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Household files live in Müru and show on every device. Files are encrypted.',
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _export,
            child: const Text('Export household ZIP'),
          ),
          if (status != null) Text('Status: $status'),
        ],
      ),
    );
  }
}
