import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/providers/finance_provider.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

void main() {
  runApp(const FinWhizApp());
}

class FinWhizApp extends StatelessWidget {
  const FinWhizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FinanceProvider()),
      ],
      child: MaterialApp.router(
        title: 'FinWhiz',
        theme: AppTheme.lightTheme,
        routerConfig: AppRouter.router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
