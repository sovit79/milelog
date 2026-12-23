import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme.dart';
import '../../domain/tracking/tracking_enums.dart';
import '../paywall/entitlement_controller.dart';
import '../paywall/paywall_screen.dart';

/// Bottom sheet for logging a drive the recorder missed (rental car, phone in
/// the bag). Backed by `TripRepository.addManualTrip`, which prices the row at
/// the rate in force on that date.
class ManualTripSheet extends ConsumerStatefulWidget {
  const ManualTripSheet({super.key});

  static Future<void> open(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (_) => const ManualTripSheet(),
  );

  @override
  ConsumerState<ManualTripSheet> createState() => _ManualTripSheetState();
}

class _ManualTripSheetState extends ConsumerState<ManualTripSheet> {
  final _miles = TextEditingController();
  final _note = TextEditingController();
  TripCategory _category = TripCategory.business;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _miles.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final distance = double.tryParse(_miles.text.trim());
    if (distance == null || distance <= 0 || distance > 2000) {
      setState(() => _error = 'Enter the distance in miles (0\u20132000).');
      return;
    }

    // Same rule as the recorder: a manual drive counts as a drive, so the
    // monthly free limit applies before anything is written.
    final used = ref.read(monthTripCountProvider).valueOrNull ?? 0;
    if (!ref.read(entitlementProvider.notifier).canStartTrip(used)) {
      if (!mounted) return;
      Navigator.of(context).pop();
      await PaywallScreen.open(context);
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    final now = DateTime.now();
    // A manual entry has no timestamps of its own: it is booked for the last
    // hour, which lands on today's date and the current rate.
    await ref.read(tripRepositoryProvider).addManualTrip(
      startedAt: now.subtract(const Duration(hours: 1)),
      endedAt: now,
      distanceMiles: distance,
      category: _category,
      purposeNote: _note.text.trim().isEmpty ? null : _note.text.trim(),
    );
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Add a drive', style: AppType.title),
          const SizedBox(height: 6),
          Text(
            'Log a business drive the recorder missed. It is booked for today.',
            style: t.bodyMedium,
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _miles,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            style: t.titleLarge,
            decoration: const InputDecoration(
              labelText: 'Distance',
              suffixText: 'mi',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _CategoryChoice(
                  label: 'Business',
                  icon: Icons.work_rounded,
                  selected: _category == TripCategory.business,
                  onTap: () => setState(() => _category = TripCategory.business),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _CategoryChoice(
                  label: 'Personal',
                  icon: Icons.person_rounded,
                  selected: _category == TripCategory.personal,
                  onTap: () => setState(() => _category = TripCategory.personal),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _note,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Purpose (optional)',
              hintText: 'Client visit, supply run\u2026',
              border: OutlineInputBorder(),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: t.bodySmall?.copyWith(color: AppColors.warn),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? 'Saving\u2026' : 'Save drive'),
          ),
        ],
      ),
    );
  }
}

class _CategoryChoice extends StatelessWidget {
  const _CategoryChoice({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? AppColors.accentDim : AppColors.surfaceHigh,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.accent : AppColors.line,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 20,
              color: selected ? AppColors.accent : AppColors.textSecondary,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: selected ? AppColors.accent : AppColors.textSecondary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
