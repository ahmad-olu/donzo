import 'package:donezo/history/history.dart';
import 'package:donezo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class ChecklistHistoryPage extends ConsumerWidget {
  const ChecklistHistoryPage({
    required this.checklistId,
    required this.checklistTitle,
    super.key,
  });

  final String checklistId;
  final String checklistTitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final sessions = ref.watch(completionSessionsProvider(checklistId));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.historyTitle(checklistTitle))),
      body: SafeArea(
        child: sessions.when(
          data: (items) {
            if (items.isEmpty) {
              return Center(child: Text(l10n.historyEmpty));
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _HistoryTrend(sessions: items);
                }

                final session = items[index - 1];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    _dateFormatter(context).format(session.completedAt),
                  ),
                  trailing: Text(
                    l10n.historyPercentage(
                      (session.completionPercentage * 100).round(),
                    ),
                  ),
                );
              },
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemCount: items.length + 1,
            );
          },
          error: (error, stackTrace) => Center(
            child: Text(l10n.historyLoadError),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }

  DateFormat _dateFormatter(BuildContext context) {
    return DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).add_jm();
  }
}

class _HistoryTrend extends StatelessWidget {
  const _HistoryTrend({required this.sessions});

  final List<CompletionSession> sessions;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      key: const ValueKey('historyTrend'),
      height: 72,
      child: CustomPaint(
        painter: _HistoryTrendPainter(
          sessions
              .map((session) => session.completionPercentage)
              .toList()
              .reversed
              .toList(),
          lineColor: colorScheme.primary,
          guideColor: colorScheme.outlineVariant,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _HistoryTrendPainter extends CustomPainter {
  const _HistoryTrendPainter(
    this.values, {
    required this.lineColor,
    required this.guideColor,
  });

  final List<double> values;
  final Color lineColor;
  final Color guideColor;

  @override
  void paint(Canvas canvas, Size size) {
    final guidePaint = Paint()
      ..color = guideColor
      ..strokeWidth = 1;
    final linePaint = Paint()
      ..color = lineColor
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final pointPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.fill;

    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      guidePaint,
    );

    if (values.isEmpty) {
      return;
    }

    final points = <Offset>[
      for (var index = 0; index < values.length; index++)
        Offset(
          values.length == 1
              ? size.width / 2
              : size.width * index / (values.length - 1),
          size.height - (size.height * values[index].clamp(0, 1)),
        ),
    ];

    if (points.length == 1) {
      canvas.drawCircle(points.single, 3, pointPaint);
      return;
    }

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }

    canvas.drawPath(path, linePaint);
    for (final point in points) {
      canvas.drawCircle(point, 3, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _HistoryTrendPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.guideColor != guideColor;
  }
}
