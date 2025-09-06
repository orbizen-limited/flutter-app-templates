import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:uni_links/uni_links.dart';
import '../config/app_config.dart';

class DeepLinkService {
  static final DeepLinkService _instance = DeepLinkService._internal();
  factory DeepLinkService() => _instance;
  DeepLinkService._internal();

  StreamSubscription? _linkSubscription;
  final StreamController<String> _linkController = StreamController<String>.broadcast();
  
  Stream<String> get linkStream => _linkController.stream;
  
  bool _isInitialized = false;
  String? _initialLink;

  Future<void> initialize() async {
    if (_isInitialized || !AppConfig.deepLinking) return;

    try {
      // Get the initial link if the app was opened from a deep link
      _initialLink = await getInitialLink();
      
      if (_initialLink != null) {
        _handleLink(_initialLink!);
      }

      // Listen for incoming links when the app is already running
      _linkSubscription = linkStream.listen(
        _handleLink,
        onError: (err) {
          if (kDebugMode) {
            print('Deep link error: $err');
          }
        },
      );

      _isInitialized = true;
      
      if (kDebugMode) {
        print('Deep link service initialized');
      }
    } on PlatformException catch (e) {
      if (kDebugMode) {
        print('Deep link platform exception: $e');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Deep link error: $e');
      }
    }
  }

  void _handleLink(String link) {
    if (kDebugMode) {
      print('Received deep link: $link');
    }

    try {
      final uri = Uri.parse(link);
      
      // Validate the link against allowed domains or schemes
      if (_isValidLink(uri)) {
        _linkController.add(link);
      } else {
        if (kDebugMode) {
          print('Invalid deep link rejected: $link');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error parsing deep link: $e');
      }
    }
  }

  bool _isValidLink(Uri uri) {
    // Check custom scheme
    if (uri.scheme == AppConfig.customScheme) {
      return true;
    }

    // Check allowed domains for http/https links
    if ((uri.scheme == 'http' || uri.scheme == 'https') && 
        uri.host.isNotEmpty) {
      
      // If no allowed domains specified, allow all
      if (AppConfig.allowedDomains.isEmpty) {
        return true;
      }
      
      // Check if domain is in allowed list
      for (final domain in AppConfig.allowedDomains) {
        if (uri.host == domain || uri.host.endsWith('.$domain')) {
          return true;
        }
      }
    }

    return false;
  }

  /// Get the initial link if the app was opened from a deep link
  String? get initialLink => _initialLink;

  /// Create a deep link URL for sharing
  String createDeepLink({
    required String path,
    Map<String, String>? parameters,
  }) {
    final uri = Uri(
      scheme: AppConfig.customScheme,
      host: 'app',
      path: path,
      queryParameters: parameters,
    );
    
    return uri.toString();
  }

  /// Create a web link that can open the app or fallback to website
  String createWebLink({
    required String fallbackUrl,
    String? path,
    Map<String, String>? parameters,
  }) {
    final deepLink = createDeepLink(path: path ?? '', parameters: parameters);
    
    // Create a web link that includes the deep link as a parameter
    final webUri = Uri.parse(fallbackUrl);
    final webParameters = Map<String, String>.from(webUri.queryParameters);
    webParameters['deep_link'] = deepLink;
    
    return webUri.replace(queryParameters: webParameters).toString();
  }

  /// Parse deep link and extract information
  Map<String, dynamic> parseDeepLink(String link) {
    try {
      final uri = Uri.parse(link);
      
      return {
        'scheme': uri.scheme,
        'host': uri.host,
        'path': uri.path,
        'parameters': uri.queryParameters,
        'fragment': uri.fragment,
      };
    } catch (e) {
      return {};
    }
  }

  /// Check if a URL should be handled as a deep link
  bool shouldHandleAsDeepLink(String url) {
    try {
      final uri = Uri.parse(url);
      return _isValidLink(uri);
    } catch (e) {
      return false;
    }
  }

  /// Handle universal links (iOS) and app links (Android)
  Future<void> handleUniversalLink(String url) async {
    if (shouldHandleAsDeepLink(url)) {
      _handleLink(url);
    }
  }

  /// Get current link handling status
  bool get isInitialized => _isInitialized;

  /// Dispose of the service
  void dispose() {
    _linkSubscription?.cancel();
    _linkController.close();
    _isInitialized = false;
  }

  /// Listen to link events
  StreamSubscription<String> listen(
    void Function(String) onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return _linkController.stream.listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  /// Test deep link functionality (debug only)
  void testDeepLink(String link) {
    if (kDebugMode) {
      _handleLink(link);
    }
  }
}
