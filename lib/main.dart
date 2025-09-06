import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'config/app_config.dart';
import 'services/notification_service.dart';
import 'services/connectivity_service.dart';
import 'services/deep_link_service.dart';
import 'providers/app_state_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/webview_screen.dart';
import 'screens/offline_screen.dart';
import 'utils/color_utils.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase (if configured)
  if (AppConfig.firebaseProjectId.isNotEmpty) {
    await Firebase.initializeApp();
  }
  
  // Initialize services
  await NotificationService().initialize();
  await DeepLinkService().initialize();
  
  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: ColorUtils.hexToColor(AppConfig.primaryColor),
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: ColorUtils.hexToColor(AppConfig.primaryColor),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  
  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  runApp(const WebAppConverterApp());
}

class WebAppConverterApp extends StatelessWidget {
  const WebAppConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppStateProvider()),
        Provider(create: (_) => ConnectivityService()),
        Provider(create: (_) => NotificationService()),
        Provider(create: (_) => DeepLinkService()),
      ],
      child: MaterialApp(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: ColorUtils.createMaterialColor(
            ColorUtils.hexToColor(AppConfig.primaryColor),
          ),
          primaryColor: ColorUtils.hexToColor(AppConfig.primaryColor),
          colorScheme: ColorScheme.fromSeed(
            seedColor: ColorUtils.hexToColor(AppConfig.primaryColor),
            secondary: ColorUtils.hexToColor(AppConfig.secondaryColor),
          ),
          appBarTheme: AppBarTheme(
            backgroundColor: ColorUtils.hexToColor(AppConfig.primaryColor),
            foregroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            systemOverlayStyle: SystemUiOverlayStyle.light,
          ),
          visualDensity: VisualDensity.adaptivePlatformDensity,
          useMaterial3: true,
        ),
        home: const SplashScreen(),
        routes: {
          '/splash': (context) => const SplashScreen(),
          '/webview': (context) => const WebViewScreen(),
          '/offline': (context) => const OfflineScreen(),
        },
        onGenerateRoute: (settings) {
          // Handle deep links
          if (settings.name?.startsWith('/deeplink') == true) {
            final uri = Uri.parse(settings.name!);
            final url = uri.queryParameters['url'];
            if (url != null) {
              return MaterialPageRoute(
                builder: (context) => WebViewScreen(initialUrl: url),
              );
            }
          }
          return null;
        },
      ),
    );
  }
}