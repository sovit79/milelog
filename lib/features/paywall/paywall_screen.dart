import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_links.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import 'entitlement_controller.dart';
import 'free_tier.dart';
import 'paywall_copy.dart';

/// The paywall. Purchases go through [EntitlementController]; until RevenueCat
/// is configured the CTA says so instead of pretending to charge.
class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const PaywallScreen()),
      );

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  String _selectedPlan = PaywallCopy.plans.first.id;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.close_rounded),
          tooltip: PaywallCopy.close,
        ),
        actions: [
          TextButton(
            onPressed: _restore,
            child: const Text(PaywallCopy.restore),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        children: [
          Text(
            PaywallCopy.kicker,
            style: t.labelMedium?.copyWith(
              color: AppColors.accent,
              letterSpacing: 1.6,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Text(PaywallCopy.headline, style: t.displaySmall),
          const SizedBox(height: 12),
          Text(PaywallCopy.subtitle,
              style: t.bodyLarge?.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 20),
          _ComparisonCard(),
          const SizedBox(height: 20),
          for (final feature in PaywallCopy.features) ...[
            _FeatureRow(feature: feature),
            const SizedBox(height: 14),
          ],
          const SizedBox(height: 8),
          for (final plan in PaywallCopy.plans) ...[
            _PlanCard(
              plan: plan,
              selected: _selectedPlan == plan.id,
              onTap: () => setState(() => _selectedPlan = plan.id),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 6),
          FilledButton(
            onPressed: _purchase,
            child: Text(PaywallCopy.cta),
          ),
          if (kDebugMode) ...[
            const SizedBox(height: 4),
            TextButton(
              onPressed: () async {
                final navigator = Navigator.of(context);
                await ref.read(entitlementProvider.notifier).debugActivate(
                      duration: const Duration(days: 365),
                    );
                navigator.maybePop();
              },
              child: const Text('Activate Pro (debug, 1 year)'),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            PaywallCopy.freeTierNote,
            textAlign: TextAlign.center,
            style: t.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          Text(
            PaywallCopy.finePrint,
            style: t.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () => _openUrl(AppLinks.terms),
                child: const Text(PaywallCopy.terms),
              ),
              const Text('·'),
              TextButton(
                onPressed: () => _openUrl(AppLinks.privacyPolicy),
                child: const Text(PaywallCopy.privacy),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _purchase() async {
    final ok = await ref
        .read(entitlementProvider.notifier)
        .purchase(productId: _selectedPlan);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).maybePop();
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(
        content: Text(
          'Payments are not connected yet. Store products and the RevenueCat '
          'key still need to be configured.',
        ),
      ));
  }

  Future<void> _restore() async {
    final ok = await ref.read(entitlementProvider.notifier).restore();
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(
          content: Text('Nothing to restore — purchases are not connected yet.'),
        ));
    }
  }

  void _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
        mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open $url')),
      );
    }
  }
}

class _ComparisonCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AppCard(
      color: AppColors.surfaceHigh,
      child: Column(
        children: [
          for (var i = 0; i < PaywallCopy.comparison.length; i++) ...[
            if (i > 0) const Divider(height: 22),
            Row(
              children: [
                Expanded(child: Text(PaywallCopy.comparison[i].$1,
                    style: t.bodyLarge)),
                Text(
                  PaywallCopy.comparison[i].$2,
                  style: t.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: i == PaywallCopy.comparison.length - 1
                        ? AppColors.accent
                        : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Competitor price as of Jan 2026. MileLog: ${money(FreeTier.annualPriceUsd)} a year.',
              style: t.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.feature});

  final PaywallFeature feature;

  IconData get _icon => switch (feature.icon) {
        'background' => Icons.gps_fixed_rounded,
        'swipe' => Icons.swipe_rounded,
        'report' => Icons.picture_as_pdf_rounded,
        _ => Icons.block_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.accentDim,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(_icon, color: AppColors.accent, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(feature.title,
                  style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(feature.body,
                  style:
                      t.bodyMedium?.copyWith(color: AppColors.textSecondary)),
            ],
          ),
        ),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.selected,
    required this.onTap,
  });

  final PaywallPlan plan;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AppCard(
      onTap: onTap,
      color: selected ? AppColors.accentDim : AppColors.surface,
      borderColor: selected ? AppColors.accent : AppColors.line,
      child: Row(
        children: [
          Icon(
            selected ? Icons.radio_button_checked : Icons.radio_button_off,
            color: selected ? AppColors.accent : AppColors.textSecondary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(plan.title,
                        style: t.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    if (plan.badge != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          plan.badge!,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF04150E),
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(plan.perMonth,
                    style:
                        t.bodySmall?.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
          Text(plan.price,
              style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
