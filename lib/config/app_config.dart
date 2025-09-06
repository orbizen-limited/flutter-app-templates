// Auto-generated app configuration
// This file will be updated by the build system

class AppConfig {
  // Basic app information
  static const String appName = 'WebApp Template';
  static const String packageName = 'com.webapp.template';
  static const String websiteUrl = 'https://example.com';
  
  // App colors
  static const String primaryColor = '#2196F3';
  static const String secondaryColor = '#FFC107';
  
  // Feature flags
  static const bool pushNotifications = true;
  static const bool offlineMode = false;
  static const bool deepLinking = true;
  static const bool allowZoom = true;
  static const bool showProgressBar = true;
  static const bool enablePullToRefresh = true;
  static const bool enableSwipeNavigation = false;
  static const bool enableFileDownload = true;
  static const bool enableFileUpload = true;
  static const bool enableCameraAccess = false;
  static const bool enableLocationAccess = false;
  
  // Asset paths
  static const String appIcon = 'assets/icons/app_icon.png';
  static const String splashScreen = 'assets/images/splash.png';
  static const String defaultFavicon = 'assets/icons/default_favicon.png';
  
  // WebView settings
  static const bool enableJavaScript = true;
  static const bool enableDomStorage = true;
  static const bool enableLocalStorage = true;
  static const bool enableCaching = true;
  static const bool clearCacheOnStart = false;
  
  // Network settings
  static const int connectionTimeoutSeconds = 30;
  static const int readTimeoutSeconds = 30;
  static const bool enableOfflineCache = true;
  static const int maxCacheSize = 100 * 1024 * 1024; // 100MB
  
  // UI settings
  static const bool showAppBar = false;
  static const bool showBottomNavigationBar = false;
  static const bool enableFullScreen = false;
  static const bool hideSystemUI = false;
  
  // Development settings
  static const bool debugMode = false;
  static const bool enableConsoleLogging = false;
  static const bool enableErrorReporting = true;
  
  // Push notification settings
  static const String firebaseProjectId = '';
  static const String oneSignalAppId = '';
  
  // Deep linking
  static const String customScheme = 'webapp';
  static const List<String> allowedDomains = [
    'example.com',
    'www.example.com',
  ];
  
  // Security settings
  static const bool enableSSLPinning = false;
  static const List<String> trustedCertificates = [];
  static const bool allowMixedContent = false;
  static const bool enableCertificateTransparency = true;
  
  // Analytics and tracking
  static const String googleAnalyticsId = '';
  static const String facebookAppId = '';
  static const bool enableAnalytics = false;
  static const bool enableCrashReporting = true;
  
  // Permissions
  static const List<String> requiredPermissions = [
    'android.permission.INTERNET',
    'android.permission.ACCESS_NETWORK_STATE',
  ];
  
  static const List<String> optionalPermissions = [
    'android.permission.CAMERA',
    'android.permission.ACCESS_FINE_LOCATION',
    'android.permission.WRITE_EXTERNAL_STORAGE',
    'android.permission.READ_EXTERNAL_STORAGE',
  ];
  
  // App store information
  static const String appStoreId = '';
  static const String playStoreId = '';
  static const String appVersion = '1.0.0';
  static const int buildNumber = 1;
  
  // Social sharing
  static const bool enableSocialSharing = true;
  static const String shareText = 'Check out this amazing app!';
  
  // Rate app
  static const bool enableRateApp = true;
  static const int rateAppAfterDays = 7;
  static const int rateAppAfterLaunches = 10;
  
  // Update checking
  static const bool enableUpdateCheck = true;
  static const String updateCheckUrl = '';
  static const bool forceUpdate = false;
  
  // Backup and restore
  static const bool enableBackup = false;
  static const bool enableAutoBackup = false;
  
  // Accessibility
  static const bool enableAccessibility = true;
  static const bool enableVoiceOver = true;
  static const bool enableHighContrast = false;
  
  // Performance
  static const bool enableHardwareAcceleration = true;
  static const bool enableImageOptimization = true;
  static const bool enableLazyLoading = true;
  
  // Localization
  static const String defaultLanguage = 'en';
  static const List<String> supportedLanguages = ['en'];
  
  // Custom user agent
  static String get userAgent {
    return 'WebAppConverter/$appVersion ($packageName)';
  }
  
  // Helper methods
  static bool get isProduction => !debugMode;
  
  static Map<String, dynamic> toMap() {
    return {
      'appName': appName,
      'packageName': packageName,
      'websiteUrl': websiteUrl,
      'primaryColor': primaryColor,
      'secondaryColor': secondaryColor,
      'pushNotifications': pushNotifications,
      'offlineMode': offlineMode,
      'deepLinking': deepLinking,
      'allowZoom': allowZoom,
      'showProgressBar': showProgressBar,
      'enableJavaScript': enableJavaScript,
      'enableDomStorage': enableDomStorage,
      'debugMode': debugMode,
    };
  }
  
  static String toJson() {
    return toMap().toString();
  }
}