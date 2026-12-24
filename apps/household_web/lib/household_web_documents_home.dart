import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_delete_confirm.dart';

import 'household_web_files.dart';
import 'household_web_zip.dart';
import 'household_web_zip_download.dart';

typedef HouseholdZipDownload =
    Future<void> Function(Uint8List bytes, String filename);

/// Household web Documents/ZIP screen. REQ-DOC-003 / REQ-WEB-001 / REQ-DOC-005
class HouseholdWebDocumentsHome extends StatefulWidget {
  const HouseholdWebDocumentsHome({
    super.key,
    required this.zip,
    this.files,
    this.download,
    this.petArchived,
    this.afterDelete,
    this.beforeWrite,
  });

  final HouseholdWebZipExporter zip;
  final HouseholdWebFileClient? files;
  final HouseholdZipDownload? download;
  final Future<bool> Function(PetId petId)? petArchived;
  final Future<void> Function(DocumentId id)? afterDelete;
  final Future<void> Function()? beforeWrite;

  @override
  State<HouseholdWebDocumentsHome> createState() =>
      _HouseholdWebDocumentsHomeState();
}

class _HouseholdWebDocumentsHomeState extends State<HouseholdWebDocumentsHome> {
  String? status;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final client = widget.files;
    if (client == null) return;
    await client.refreshListed(flushWrites: await _writesAllowed());
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _export({PetId? petId}) async {
    await widget.files?.refreshListed(flushWrites: await _writesAllowed());
    final bytes = petId == null
        ? await widget.zip.exportHousehold()
        : await widget.zip.exportPet(petId);
    if (bytes != null) {
      final save = widget.download ?? downloadHouseholdZip;
      final name = petId == null
          ? 'muru-household.zip'
          : 'muru-${petId.value}.zip';
      await save(bytes, name);
    }
    setState(() {
      if (bytes == null) {
        status = widget.zip.error ?? 'No documents to export';
        return;
      }
      status = widget.zip.error ?? 'shared';
    });
    assert(status != null, 'post: zip status');
  }

  Future<void> _delete() async {
    final client = widget.files;
    if (client != null) {
      await client.refreshListed(flushWrites: await _writesAllowed());
    }
    if (client == null || client.listedIds.isEmpty) {
      setState(() => status = 'need-doc');
      return;
    }
    await _deleteId(client.listedIds.last);
  }

  Future<void> _syncArchived(HouseholdWebFileClient client, DocumentId id) async {
    final lookup = widget.petArchived;
    final petId = client.petOf(id);
    if (lookup == null || petId == null) return;
    client.archived = await lookup(petId);
  }

  Future<bool> _writesAllowed() async {
    try {
      await widget.beforeWrite?.call();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _deleteId(DocumentId id) async {
    final client = widget.files;
    if (client == null) return;
    final ok = await confirmHouseholdFileDelete(context);
    if (!ok) return;
    assert(id.value.isNotEmpty, 'pre: id');
    try {
      await widget.beforeWrite?.call();
    } catch (_) {
      setState(() {
        status = 'Could not confirm household session; retry';
      });
      return;
    }
    await _syncArchived(client, id);
    await client.delete(id);
    if (client.error == null) {
      await widget.afterDelete?.call(id);
    }
    setState(() {
      status = client.error ?? 'doc-deleted';
    });
    assert(
      client.error != null || !client.listedIds.contains(id),
      'post: deleted or error',
    );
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
          ..._petExportButtons(),
          FilledButton(
            onPressed: _delete,
            child: const Text('Delete household file'),
          ),
          ..._fileDeleteButtons(),
          if (status != null) Text('Status: $status'),
        ],
      ),
    );
  }

  List<Widget> _petExportButtons() {
    final client = widget.files;
    if (client == null) return const [];
    final seen = <String>{};
    final out = <Widget>[];
    const max = 100000;
    var n = 0;
    for (final id in client.listedIds) {
      if (n >= max) break;
      n++;
      final petId = client.petOf(id);
      if (petId == null || !seen.add(petId.value)) continue;
      out.add(
        FilledButton(
          onPressed: () => _export(petId: petId),
          child: Text('Export ${petId.value} ZIP'),
        ),
      );
    }
    return out;
  }

  List<Widget> _fileDeleteButtons() {
    final client = widget.files;
    if (client == null) return const [];
    final out = <Widget>[];
    const max = 100000;
    var n = 0;
    for (final id in client.listedIds) {
      if (n >= max) break;
      n++;
      out.add(
        FilledButton(
          onPressed: () => _deleteId(id),
          child: Text('Delete ${id.value}'),
        ),
      );
    }
    return out;
  }
}
