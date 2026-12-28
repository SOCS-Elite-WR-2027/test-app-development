import 'dart:math';

import 'package:flutter/material.dart';

import '../models/reminder.dart';
import '../providers/reminder_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Analytics dashboard displaying total reminders, completed tasks,
/// pending tasks, completion ring chart, and category statistics.
class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key, required this.provider});

  final ReminderProvider provider;

  @override
  Widget build(BuildContext context) {
    final all = provider.reminders;
    final completed = provider.completedReminders;
    final pending = provider.activeReminders;
    final total = all.length;
    final completionRatio = total == 0 ? 0.0 : completed.length / total;
    final completionPercent = (completionRatio * 100).round();

    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    final categoryCounts = {
      for (final cat in ReminderCategory.values)
        cat: all.where((r) => r.category == cat).length,
    };
    final maxCategoryCount = categoryCounts.values.fold<int>(
      1,
      (prev, next) => next > prev ? next : prev,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: AppSpacing.screenPadding,
            children: [
              // Summary stat cards (2x2)
              Row(
                children: [
                  Expanded(
                    child: _AnalyticsStatCard(
                      icon: Icons.all_inbox_rounded,
                      color: AppColors.primaryBlue,
                      label: 'Total Reminders',
                      value: '$total',
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _AnalyticsStatCard(
                      icon: Icons.check_circle_rounded,
                      color: AppColors.success,
                      label: 'Completed Tasks',
                      value: '${completed.length}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: _AnalyticsStatCard(
                      icon: Icons.pending_actions_rounded,
                      color: AppColors.warning,
                      label: 'Pending Tasks',
                      value: '${pending.length}',
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _AnalyticsStatCard(
                      icon: Icons.pie_chart_rounded,
                      color: AppColors.secondaryPurple,
                      label: 'Completion Rate',
                      value: '$completionPercent%',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),

              // Donut / Ring Chart Card
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: AppRadius.card,
                  border: Border.all(color: colorScheme.outlineVariant),
                  boxShadow: AppShadows.card(brightness),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 112,
                      height: 112,
                      child: CustomPaint(
                        painter: _CompletionRingPainter(
                          progress: completionRatio,
                          trackColor: colorScheme.surfaceContainerHighest,
                          progressColor: AppColors.success,
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '$completionPercent%',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              Text(
                                'Done',
                                style: AppTextStyles.mutedCaption(context),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xl),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Task Progress',
                            style: AppTextStyles.sectionTitle(context),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _LegendRow(
                            color: AppColors.success,
                            label: 'Completed',
                            count: completed.length,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          _LegendRow(
                            color: AppColors.warning,
                            label: 'Pending',
                            count: pending.length,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              // Category Statistics Bar Chart
              Text(
                'Category Statistics',
                style: AppTextStyles.sectionTitle(context),
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: AppSpacing.cardPadding,
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: AppRadius.card,
                  border: Border.all(color: colorScheme.outlineVariant),
                  boxShadow: AppShadows.card(brightness),
                ),
                child: Column(
                  children: ReminderCategory.values.map((cat) {
                    final count = categoryCounts[cat] ?? 0;
                    final fraction = count / maxCategoryCount;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: cat.color.withValues(
                                alpha: isDark ? 0.22 : 0.12,
                              ),
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                            child: Icon(cat.icon, size: 18, color: cat.color),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      cat.label,
                                      style: AppTextStyles.cardTitle(context)
                                          ?.copyWith(fontSize: 13),
                                    ),
                                    Text(
                                      '$count',
                                      style: AppTextStyles.badgeLabel(cat.color),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: AppRadius.badge,
                                  child: LinearProgressIndicator(
                                    value: fraction,
                                    minHeight: 7,
                                    backgroundColor:
                                        colorScheme.surfaceContainerHighest,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      cat.color,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnalyticsStatCard extends StatelessWidget {
  const _AnalyticsStatCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: colorScheme.outlineVariant),
        boxShadow: AppShadows.card(brightness),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(
                alpha: brightness == Brightness.dark ? 0.22 : 0.12,
              ),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          Text(label, style: AppTextStyles.mutedCaption(context)),
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.label,
    required this.count,
  });

  final Color color;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        Text(
          '$count',
          style: AppTextStyles.cardTitle(context)?.copyWith(fontSize: 14),
        ),
      ],
    );
  }
}

class _CompletionRingPainter extends CustomPainter {
  const _CompletionRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (min(size.width, size.height) - 12) / 2;
    const strokeWidth = 11.0;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        2 * pi * progress.clamp(0.0, 1.0),
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CompletionRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor;
  }
}
