import 'package:flutter/material.dart';

import '../../core/constants/safety_tips.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/time_ago.dart';
import '../../models/scan_result.dart';
import '../../services/scan_store.dart';
import '../result/result_screen.dart';

/// Screen 3: Scan History and Safety Guide.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _store = ScanStore.instance;
  String _query = '';
  Verdict? _filter; // null = All

  @override
  void initState() {
    super.initState();
    _store.addListener(_onStore);
  }

  @override
  void dispose() {
    _store.removeListener(_onStore);
    super.dispose();
  }

  void _onStore() {
    if (mounted) setState(() {});
  }

  List<ScanResult> get _visible {
    return _store.items.where((r) {
      final okFilter = _filter == null || r.verdict == _filter;
      final okQuery =
          _query.isEmpty ||
          r.input.toLowerCase().contains(_query.toLowerCase());
      return okFilter && okQuery;
    }).toList();
  }

  Future<void> _confirmClearAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete all scan history?'),
        content: const Text("This can't be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) await _store.clear();
  }

  void _showTip(SafetyTip tip) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(tip.icon, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  tip.title,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(tip.body, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    final textTheme = Theme.of(context).textTheme;

    const filters = <(String, Verdict?)>[
      ('All', null),
      ('Safe', Verdict.safe),
      ('Suspicious', Verdict.suspicious),
      ('Scam', Verdict.scam),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Clear all',
            onPressed: _store.total == 0 ? null : _confirmClearAll,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              onChanged: (v) => setState(() => _query = v.trim()),
              decoration: const InputDecoration(
                hintText: 'Search scans...',
                prefixIcon: Icon(Icons.search),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                for (final f in filters)
                  ChoiceChip(
                    label: Text(f.$1),
                    selected: _filter == f.$2,
                    onSelected: (_) => setState(() => _filter = f.$2),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            if (visible.isEmpty)
              _emptyState(textTheme)
            else
              ...visible.map(_historyCard),

            const SizedBox(height: 16),
            Text(
              'Safety Guide',
              style: textTheme.titleLarge?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 120,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: safetyTips.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (_, i) {
                  final tip = safetyTips[i];
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _showTip(tip),
                    child: Container(
                      width: 140,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceFor(context),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.borderFor(context)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(tip.icon, color: AppColors.primary, size: 28),
                          Text(
                            tip.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState(TextTheme textTheme) {
    final noScansAtAll = _store.total == 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(Icons.shield_outlined, size: 64, color: AppColors.textSecondary),
          const SizedBox(height: 12),
          Text(
            noScansAtAll
                ? 'No scans yet. Check your first message!'
                : 'No scans match your search.',
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _historyCard(ScanResult r) {
    final preview = r.input.length > 40
        ? '${r.input.substring(0, 40)}...'
        : r.input;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Dismissible(
        key: ValueKey(r.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: AppColors.scam,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.delete, color: Colors.white),
        ),
        onDismissed: (_) => _store.remove(r.id),
        child: Material(
          color: AppColors.surfaceFor(context),
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: AppColors.borderFor(context)),
          ),
          child: InkWell(
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => ResultScreen(result: r))),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(width: 6, color: r.verdict.color), // colour stripe
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                r.verdict.icon,
                                color: r.verdict.color,
                                size: 20,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${r.score}',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  preview,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${r.verdict.label} · ${timeAgo(r.scannedAt)}',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
