import 'dart:async';

import 'package:donezo/app/view/app_route.dart';
import 'package:donezo/checklists/checklists.dart';
import 'package:donezo/l10n/l10n.dart';
import 'package:donezo/reminders/reminders.dart';
import 'package:donezo/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final appNavigatorKey = GlobalKey<NavigatorState>();

class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();

    _lifecycleListener = AppLifecycleListener(
      onResume: () {
        if (mounted) {
          ref.invalidate(checklistsControllerProvider);
        }
      },
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(
        ref
            .read(reminderNotificationServiceProvider)
            .initialize(onTap: _openChecklistFromNotification),
      );
    });
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: appNavigatorKey,
      title: 'Donezo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const ChecklistsHomePage(),
    );
  }

  void _openChecklistFromNotification(String payload) {
    final checklistId = ReminderNotificationService.checklistIdFromPayload(
      payload,
    );
    if (checklistId == null) {
      return;
    }

    final navigator = appNavigatorKey.currentState;
    if (navigator == null) {
      return;
    }

    unawaited(
      navigator.push(
        fadeThroughRoute<void>(
          builder: (_) => ChecklistDetailPage(checklistId: checklistId),
        ),
      ),
    );
  }
}
