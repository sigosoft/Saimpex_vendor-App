import 'package:flutter/material.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/resources/colors.dart';

/// R2-BUG-059: the restaurant sets the preparation time when it accepts an
/// order. Returns the minutes, or null when the vendor backs out (the order
/// is then not accepted).
Future<int?> askPrepTime(BuildContext context, {int initial = 15}) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _PrepTimeSheet(initial: initial),
  );
}

class _PrepTimeSheet extends StatefulWidget {
  const _PrepTimeSheet({required this.initial});
  final int initial;

  @override
  State<_PrepTimeSheet> createState() => _PrepTimeSheetState();
}

class _PrepTimeSheetState extends State<_PrepTimeSheet> {
  late final List<int> _choices = {
    5, 10, 15, 20, 30, 45, 60, widget.initial,
  }.toList()..sort();
  late int _minutes = widget.initial;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.rsPrepTimeTitle,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final m in _choices)
                  ChoiceChip(
                    label: Text('$m ${s.rsMinAbbr}'),
                    selected: _minutes == m,
                    selectedColor: colorPrimary.withValues(alpha: 0.15),
                    onSelected: (_) => setState(() => _minutes = m),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(s.cancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(_minutes),
                    child: Text(
                      s.accept,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
