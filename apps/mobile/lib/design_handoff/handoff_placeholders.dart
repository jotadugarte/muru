import 'package:flutter/material.dart';
import 'package:muru_mobile/design_handoff/screen_catalog.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';

/// Minimal no-polish empty/error banners for design handoff (DH-5=B).
class HandoffStateBanner extends StatelessWidget {
  const HandoffStateBanner({
    super.key,
    required this.state,
  });

  final HandoffStateKind state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final emptyText = l10n?.handoffEmptyPlaceholder ?? 'Empty state';
    final errorText = l10n?.handoffErrorPlaceholder ?? 'Error state';
    if (state == HandoffStateKind.empty) {
      return _Banner(
        label: 'EMPTY',
        message: emptyText,
        color: const Color(0xFFE8E8E8),
      );
    }
    if (state == HandoffStateKind.error) {
      return _Banner(
        label: 'ERROR',
        message: errorText,
        color: const Color(0xFFFFE0E0),
      );
    }
    return const SizedBox.shrink();
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.label,
    required this.message,
    required this.color,
  });

  final String label;
  final String message;
  final Color color;

  @override
  Widget build(BuildContext context) {
    assert(label.isNotEmpty, 'pre: label');
    return Container(
      width: double.infinity,
      color: color,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(message),
        ],
      ),
    );
  }
}
