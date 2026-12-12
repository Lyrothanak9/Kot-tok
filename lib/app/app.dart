import 'package:flutter/material.dart';
import 'package:kot_tok/app/routes.dart';
import 'package:kot_tok/app/theme/app_theme.dart';
import 'package:provider/provider.dart';

import '../features/auth/providers/auth_provider.dart';
import '../features/Navigation/provider/bottom_app_bar_provider.dart';
import '../features/home/providers/category_provider.dart';
import '../features/home/providers/home_provider.dart';
import '../features/splash/provider/splash_provider.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => BottomAppBarProvider()),
        ChangeNotifierProvider(create: (_) => SplashProvider()),
        ChangeNotifierProvider(create: (_) => HomeProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider())
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        initialRoute: AppRoutes.splash,
        routes: AppRoutes.routes,
        
      ),
    );
  }
}
