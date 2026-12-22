import 'package:flutter/material.dart';

/// Ask before household-wide file delete. REQ-DOC-005 / OS-7
Future<bool> confirmHouseholdFileDelete(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        title: const Text('Delete this household file?'),
        content: const Text(
          'This removes the file for the whole household. There is no trash.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Confirm delete'),
          ),
        ],
      );
    },
  );
  return ok == true;
}
