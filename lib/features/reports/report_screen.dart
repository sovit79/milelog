import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_review/in_app_review.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../app/providers.dart';
import '../../domain/reports/report_models.dart';
import '../paywall/entitlement_controller.dart';
import '../paywall/paywall_screen.dart';
import '../trips/trip_geocoding.dart';
import 'report_controller.dart';

class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ReportScreen()),
      );

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  late int _year = DateTime.now().year;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final reportAsync = ref.watch(reportProvider(_year));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tax report'),
        actions: [
          DropdownButton<int>(
            value: _year,
            underline: const SizedBox.shrink(),
            dropdownColor: AppColors.surfaceHigh,
            items: [
              for (final y in [_year + 1, _year, _year - 1, _year - 2])
                DropdownMenuItem(value: y, child: Text('$y')),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _year = value);
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: reportAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Padding(
          padding: const EdgeInsets.all(24),
          child: Text('Could not build the report: $e',
              style: t.bodyMedium?.copyWith(color: AppColors.warn)),
        ),
        data: (report) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Text('TAX YEAR $_year', style: _kicker(t)),
            const SizedBox(height: 10),
            _SummaryCard(report: report),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _busy ? null : () => _export(pdf: true),
                    icon: const Icon(Icons.picture_as_pdf_rounded, size: 20),
                    label: Text(_busy ? 'Working…' : 'PDF'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _busy ? null : () => _export(pdf: false),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.surfaceHigh,
                      foregroundColor: AppColors.textPrimary,
                    ),
                    icon: const Icon(Icons.table_chart_rounded, size: 20),
                    label: const Text('CSV'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Both files open in the share sheet, so you can email them to your '
              'accountant straight from the phone.',
              style: t.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
            if (report.unclassifiedTrips > 0) ...[
              const SizedBox(height: 14),
              AppCard(
                borderColor: AppColors.warn.withValues(alpha: 0.4),
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(Icons.help_outline_rounded,
                        color: AppColors.warn, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${report.unclassifiedTrips} trips are unclassified and '
                        'excluded. Classify them to add them to this report.',
                        style: t.bodySmall?.copyWith(color: AppColors.warn),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (report.rateNotes.isNotEmpty) ...[
              const SizedBox(height: 14),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('RATES APPLIED', style: _kicker(t)),
                    const SizedBox(height: 8),
                    for (final note in report.rateNotes)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(note,
                            style: t.bodySmall
                                ?.copyWith(color: AppColors.textSecondary)),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Text('Trips in this report', style: t.titleMedium),
                const Spacer(),
                Text('${report.rows.length}', style: t.titleMedium),
              ],
            ),
            const SizedBox(height: 10),
            if (report.isEmpty)
              AppCard(
                padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 18),
                child: Column(
                  children: [
                    const Icon(Icons.receipt_long_rounded,
                        size: 34, color: AppColors.textSecondary),
                    const SizedBox(height: 10),
                    Text('No business trips in $_year',
                        style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(
                      'Classify a drive as business and it shows up here.',
                      textAlign: TextAlign.center,
                      style: t.bodySmall?.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              )
            else
              for (final row in report.rows.take(60))
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _RowTile(row: row),
                ),
            if (report.rows.length > 60)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Showing 60 of ${report.rows.length}. The export contains all of them.',
                  style: t.bodySmall?.copyWith(color: AppColors.textSecondary),
                ),
              ),
          ],
        ),
      ),
    );
  }

  TextStyle? _kicker(TextTheme t) => AppType.label;

  /// Post-use star prompt (1-5). 4-5 stars -> Google Play in-app review;
  /// 1-3 stars stay in-app (never push unhappy users to the store).
  Future<void> _promptStars() async {
    int picked = 0;
    final result = await showModalBottomSheet<int>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'MileLog, 별로 몇 개?',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 1; i <= 5; i++)
                      IconButton(
                        iconSize: 48,
                        icon: Icon(
                          i <= picked ? Icons.star : Icons.star_border,
                          color: Colors.amberAccent,
                        ),
                        onPressed: () => setSheet(() => picked = i),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('나중에'),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(120, 48),
                      ),
                      onPressed: picked == 0
                          ? null
                          : () => Navigator.pop(ctx, picked),
                      child: const Text('평가 보내기'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (result == null || !mounted) return;
    if (result >= 4) {
      try {
        final review = InAppReview.instance;
        if (await review.isAvailable()) {
          await review.requestReview();
        } else {
          await review.openStoreListing();
        }
      } catch (_) {
        // Play not present (sideloaded build): keep the in-app rating only.
      }
    }
  }

  Future<void> _export({required bool pdf}) async {
    // Exports are the paid feature: the data stays free, the paperwork does not.
    if (!ref.read(entitlementProvider.notifier).canExport) {
      await PaywallScreen.open(context);
      return;
    }
    setState(() => _busy = true);
    try {
      // Fill in missing addresses first so the export is not full of
      // "(no address)" — but never let a slow or unavailable geocoder/database
      // block the paperwork. Both steps are time-boxed.
      final geocoding = ref.read(tripGeocodingProvider);
      try {
        final rows = await ref
            .read(tripDaoProvider)
            .forYear(_year)
            .timeout(const Duration(seconds: 2));
        geocoding.prime(rows);
        await geocoding.flush(budget: const Duration(seconds: 2));
      } catch (_) {
        // Addresses are a nice-to-have; the report still exports.
      }

      final report = await ref.refresh(reportProvider(_year).future);
      final exporter = ref.read(reportExporterProvider);
      final ok = pdf ? await exporter.exportPdf(report) : await exporter.exportCsv(report);
      if (!mounted) return;
      if (!ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No app available to share the file.')),
        );
      } else {
        // Post-use moment: the export succeeded -> ask for stars right away.
        await _promptStars();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.report});

  final TripReport report;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AppCard(
      color: AppColors.surfaceHigh,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel('DEDUCTION'),
          const SizedBox(height: 8),
          Text(
            money(report.businessDeductionUsd),
            style: AppType.display.copyWith(fontSize: 46),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.line),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _Stat(
                  label: 'Business miles',
                  value: milesInt(report.businessMiles),
                ),
              ),
              Expanded(
                child: _Stat(label: 'Trips', value: '${report.rows.length}'),
              ),
              Expanded(
                child: _Stat(
                  label: 'Personal miles',
                  value: milesInt(report.personalMiles),
                ),
              ),
            ],
          ),
          if (report.usedFallbackRate) ...[
            const SizedBox(height: 12),
            Text(
              'Some rows used the nearest published rate. Check them before filing.',
              style: t.bodySmall?.copyWith(color: AppColors.warn),
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: t.bodySmall?.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 2),
        Text(value, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class _RowTile extends StatelessWidget {
  const _RowTile({required this.row});

  final ReportRow row;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 62,
            child: Text(
              '${row.date.month}/${row.date.day}',
              style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        row.from,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodyMedium,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(Icons.arrow_forward_rounded,
                          size: 13, color: AppColors.textSecondary),
                    ),
                    Flexible(
                      child: Text(
                        row.to,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodyMedium,
                      ),
                    ),
                  ],
                ),
                Text(
                  row.purpose,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodySmall?.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(money(row.deductionUsd),
                  style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w800)),
              Text('${row.miles.toStringAsFixed(1)} mi · ${centsPerMile(row.ratePerMile)}/mi',
                  style: t.bodySmall?.copyWith(color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}
