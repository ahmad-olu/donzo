import 'package:donezo/checklists/domain/models/checklist.dart';
import 'package:donezo/checklists/domain/models/reset_policy.dart';

class ResetPolicyScheduler {
  const ResetPolicyScheduler();

  Checklist applyIfDue(Checklist checklist, DateTime now) {
    if (!isDue(checklist, now)) {
      return checklist;
    }

    return checklist.copyWith(
      items: [
        for (final item in checklist.items) item.copyWith(isChecked: false),
      ],
      lastResetAt: now,
      updatedAt: now,
    );
  }

  bool isDue(Checklist checklist, DateTime now) {
    final anchor = checklist.lastResetAt ?? checklist.createdAt;

    return switch (checklist.resetPolicy.type) {
      ResetPolicyType.manual || ResetPolicyType.onClose => false,
      ResetPolicyType.daily => !_isSameCalendarDay(anchor, now),
      ResetPolicyType.weekly =>
        now.difference(anchor) >= const Duration(days: 7),
      ResetPolicyType.custom => _isCustomResetDue(checklist, anchor, now),
    };
  }

  bool _isSameCalendarDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool _isCustomResetDue(Checklist checklist, DateTime anchor, DateTime now) {
    final interval = checklist.resetPolicy.interval;
    if (interval == null) {
      return false;
    }

    return now.difference(anchor) >= interval;
  }
}
