import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../providers/app_state_provider.dart';
import '../services/connectivity_service.dart';
import '../services/deep_link_service.dart';
import '../utils/color_utils.dart';
import 'offline_screen.dart';

class WebViewScreen extends StatefulWidget {
  final String? initialUrl;
  
  const WebViewScreen({
    super.key,
    this.initialUrl,
  });

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  String _currentUrl = '';

  @override
  void initState() {
    super.initState();
    _initializeWebView();
    _setupConnectivityListener();
    _setupDeepLinkListener();
  }

  void _initializeWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(AppConfig.enableJavaScript 
          ? JavaScriptMode.unrestricted 
          : JavaScriptMode.disabled)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            setState(() {
              _isLoading = progress < 100;
            });
            
            final appState = Provider.of<AppStateProvider>(context, listen: false);
            appState.setLoadingProgress(progress / 100.0);
          },
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
              _currentUrl = url;
            });
            
            final appState = Provider.of<AppStateProvider>(context, listen: false);
            appState.setLoading(true);
            appState.setCurrentUrl(url);
            appState.clearError();
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
            
            final appState = Provider.of<AppStateProvider>(context, listen: false);
            appState.setLoading(false);
            
            // Update navigation state
            _updateNavigationState();
            
            // Get page title
            _controller.getTitle().then((title) {
              if (title != null) {
                appState.setPageTitle(title);
              }
            });
          },
          onWebResourceError: (WebResourceError error) {
            final appState = Provider.of<AppStateProvider>(context, listen: false);
            appState.setError('Failed to load page: ${error.description}');
            
            if (error.errorCode == -2) {
              // Network error - show offline screen
              _showOfflineScreen();
            }
          },
          onNavigationRequest: (NavigationRequest request) {
            return _handleNavigationRequest(request);
          },
        ),
      )
      ..addJavaScriptChannel(
        'FlutterApp',
        onMessageReceived: (JavaScriptMessage message) {
          _handleJavaScriptMessage(message.message);
        },
      );

    // Load initial URL
    final initialUrl = widget.initialUrl ?? AppConfig.websiteUrl;
    _controller.loadRequest(Uri.parse(initialUrl));
  }

  void _setupConnectivityListener() {
    final connectivityService = Provider.of<ConnectivityService>(context, listen: false);
    connectivityService.connectionStatusStream.listen((isConnected) {
      final appState = Provider.of<AppStateProvider>(context, listen: false);
      appState.setOnlineStatus(isConnected);
      
      if (!isConnected) {
        _showOfflineScreen();
      }
    });
  }

  void _setupDeepLinkListener() {
    final deepLinkService = Provider.of<DeepLinkService>(context, listen: false);
    deepLinkService.listen((String link) {
      _handleDeepLink(link);
    });
  }

  Future<void> _updateNavigationState() async {
    final canGoBack = await _controller.canGoBack();
    final canGoForward = await _controller.canGoForward();
    
    final appState = Provider.of<AppStateProvider>(context, listen: false);
    appState.setNavigationState(
      canGoBack: canGoBack,
      canGoForward: canGoForward,
    );
  }

  NavigationDecision _handleNavigationRequest(NavigationRequest request) {
    final url = request.url;
    
    // Handle deep links
    final deepLinkService = Provider.of<DeepLinkService>(context, listen: false);
    if (deepLinkService.shouldHandleAsDeepLink(url)) {
      _handleDeepLink(url);
      return NavigationDecision.prevent;
    }
    
    // Handle external links
    if (_shouldOpenExternally(url)) {
      _launchExternalUrl(url);
      return NavigationDecision.prevent;
    }
    
    return NavigationDecision.navigate;
  }

  bool _shouldOpenExternally(String url) {
    final uri = Uri.parse(url);
    
    // Open external apps for specific schemes
    final externalSchemes = ['mailto', 'tel', 'sms', 'whatsapp', 'telegram'];
    if (externalSchemes.contains(uri.scheme)) {
      return true;
    }
    
    // Open external browser for certain domains (if configured)
    // This could be made configurable
    return false;
  }

  Future<void> _launchExternalUrl(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not launch $url')),
        );
      }
    }
  }

  void _handleDeepLink(String link) {
    // Parse deep link and navigate accordingly
    final deepLinkService = Provider.of<DeepLinkService>(context, listen: false);
    final linkData = deepLinkService.parseDeepLink(link);
    
    if (linkData.containsKey('parameters')) {
      final parameters = linkData['parameters'] as Map<String, String>;
      if (parameters.containsKey('url')) {
        _controller.loadRequest(Uri.parse(parameters['url']!));
      }
    }
  }

  void _handleJavaScriptMessage(String message) {
    // Handle messages from JavaScript
    try {
      // You can parse JSON messages and handle them accordingly
      // For example, to handle custom app actions from the website
      if (message.startsWith('navigate:')) {
        final url = message.substring(9);
        _controller.loadRequest(Uri.parse(url));
      }
    } catch (e) {
      // Handle parsing errors
    }
  }

  void _showOfflineScreen() {
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const OfflineScreen()),
      );
    }
  }

  Future<void> _refresh() async {
    await _controller.reload();
  }

  Future<void> _goBack() async {
    if (await _controller.canGoBack()) {
      await _controller.goBack();
    }
  }

  Future<void> _goForward() async {
    if (await _controller.canGoForward()) {
      await _controller.goForward();
    }
  }

  void _showMenu() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _buildMenuBottomSheet(),
    );
  }

  Widget _buildMenuBottomSheet() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.refresh),
            title: const Text('Refresh'),
            onTap: () {
              Navigator.pop(context);
              _refresh();
            },
          ),
          ListTile(
            leading: const Icon(Icons.share),
            title: const Text('Share'),
            onTap: () {
              Navigator.pop(context);
              _shareCurrentPage();
            },
          ),
          ListTile(
            leading: const Icon(Icons.open_in_browser),
            title: const Text('Open in Browser'),
            onTap: () {
              Navigator.pop(context);
              _openInBrowser();
            },
          ),
          if (AppConfig.debugMode) ...[
            const Divider(),
            ListTile(
              leading: const Icon(Icons.bug_report),
              title: const Text('Debug Info'),
              onTap: () {
                Navigator.pop(context);
                _showDebugInfo();
              },
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _shareCurrentPage() async {
    // Implement sharing functionality
    // You might want to use the share_plus package
  }

  Future<void> _openInBrowser() async {
    try {
      final uri = Uri.parse(_currentUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open in browser')),
      );
    }
  }

  void _showDebugInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Debug Info'),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Current URL: $_currentUrl'),
            Text('App Name: ${AppConfig.appName}'),
            Text('Package: ${AppConfig.packageName}'),
            Text('Website: ${AppConfig.websiteUrl}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        
        if (await _controller.canGoBack()) {
          _controller.goBack();
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppConfig.showAppBar ? _buildAppBar() : null,
        body: Column(
          children: [
            if (AppConfig.showProgressBar && _isLoading)
              LinearProgressIndicator(
                color: ColorUtils.hexToColor(AppConfig.primaryColor),
                backgroundColor: ColorUtils.hexToColor(AppConfig.primaryColor).withValues(alpha: 0.2),
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: AppConfig.enablePullToRefresh ? _refresh : () async {},
                child: WebViewWidget(controller: _controller),
              ),
            ),
          ],
        ),
        floatingActionButton: AppConfig.debugMode 
            ? FloatingActionButton(
                onPressed: _showMenu,
                backgroundColor: ColorUtils.hexToColor(AppConfig.primaryColor),
                child: const Icon(Icons.menu, color: Colors.white),
              )
            : null,
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Consumer<AppStateProvider>(
        builder: (context, appState, child) {
          return Text(
            appState.pageTitle.isNotEmpty 
                ? appState.pageTitle 
                : AppConfig.appName,
            style: const TextStyle(color: Colors.white),
          );
        },
      ),
      backgroundColor: ColorUtils.hexToColor(AppConfig.primaryColor),
      actions: [
        Consumer<AppStateProvider>(
          builder: (context, appState, child) {
            return IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: appState.canGoBack ? _goBack : null,
            );
          },
        ),
        Consumer<AppStateProvider>(
          builder: (context, appState, child) {
            return IconButton(
              icon: const Icon(Icons.arrow_forward, color: Colors.white),
              onPressed: appState.canGoForward ? _goForward : null,
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.refresh, color: Colors.white),
          onPressed: _refresh,
        ),
        IconButton(
          icon: const Icon(Icons.more_vert, color: Colors.white),
          onPressed: _showMenu,
        ),
      ],
    );
  }
}
