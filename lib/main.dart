import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fixxev/core/router/app_router.dart';
import 'package:fixxev/core/config/url_strategy.dart';
import 'package:provider/provider.dart';
import 'package:fixxev/core/providers/theme_provider.dart';
import 'package:fixxev/core/providers/auth_provider.dart';

void main() async {
  // Configure URL strategy
  configureUrlStrategy();

  WidgetsFlutterBinding.ensureInitialized();

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: const FixxevApp(),
    ),
  );
}

class FixxevApp extends StatelessWidget {
  const FixxevApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp.router(
          title: 'FIXXEV',
          debugShowCheckedModeBanner: false,
          theme: themeProvider.themeData,
          routerConfig: AppRouter.router,
        );
      },
    );
  }
}
