import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/providers/auth_state_provider.dart';
import 'routing/app_router.dart';

class DaycareApp extends ConsumerStatefulWidget {
  const DaycareApp({super.key, this.restoreOnInit = true});

  final bool restoreOnInit;

  @override
  ConsumerState<DaycareApp> createState() => _DaycareAppState();
}

class _DaycareAppState extends ConsumerState<DaycareApp> {
  @override
  void initState() {
    super.initState();
    if (widget.restoreOnInit) {
      Future.microtask(() {
        ref.read(authSessionProvider.notifier).restoreSession();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}
