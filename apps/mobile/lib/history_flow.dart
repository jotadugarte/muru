import 'package:flutter/material.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';

/// Non-layout History controller. REQ-HIST-001/002
class HistoryController {
  HistoryController({
    required this.feed,
  });

  HouseholdHistoryFeed feed;
  bool clinicalFilter = false;
  String? status;
  String? lastShortcut;

  List<HouseholdHistoryEntry> entries() =>
      clinicalFilter ? feed.clinicalNotesOnly() : feed.dayToDay();

  void toggleClinicalFilter() {
    clinicalFilter = !clinicalFilter;
    status = clinicalFilter ? 'clinical-on' : 'clinical-off';
  }

  void openWeightShortcut() {
    lastShortcut = const HistoryClinicalShortcuts().weightRoute;
    status = 'shortcut-weight';
  }

  void openLabsShortcut() {
    lastShortcut = const HistoryClinicalShortcuts().labsRoute;
    status = 'shortcut-labs';
  }
}

class HistoryHome extends StatelessWidget {
  const HistoryHome({super.key, required this.controller});
  final HistoryController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rows = controller.entries();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitleHistory)),
      body: ListView(
        children: [
          Text(l10n.antiDiagnosisCopy),
          FilledButton(
            onPressed: () {
              controller.toggleClinicalFilter();
              (context as Element).markNeedsBuild();
            },
            child: Text(l10n.historyClinicalFilter),
          ),
          FilledButton(
            onPressed: () {
              controller.openWeightShortcut();
              (context as Element).markNeedsBuild();
            },
            child: Text(l10n.historyShortcutWeight),
          ),
          FilledButton(
            onPressed: () {
              controller.openLabsShortcut();
              (context as Element).markNeedsBuild();
            },
            child: Text(l10n.historyShortcutLabs),
          ),
          Text('${l10n.historyEntryCount}: ${rows.length}'),
          if (controller.status != null) Text(controller.status!),
          for (final row in rows.take(20))
            Text('${row.sourceKind.wire} · ${row.author.value}'),
        ],
      ),
    );
  }
}
