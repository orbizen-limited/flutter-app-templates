import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class AppStateProvider extends ChangeNotifier {
  bool _isOnline = true;
  bool _isLoading = false;
  String _currentUrl = '';
  String _pageTitle = '';
  double _loadingProgress = 0.0;
  bool _canGoBack = false;
  bool _canGoForward = false;
  String _errorMessage = '';
  bool _hasError = false;

  // Getters
  bool get isOnline => _isOnline;
  bool get isLoading => _isLoading;
  String get currentUrl => _currentUrl;
  String get pageTitle => _pageTitle;
  double get loadingProgress => _loadingProgress;
  bool get canGoBack => _canGoBack;
  bool get canGoForward => _canGoForward;
  String get errorMessage => _errorMessage;
  bool get hasError => _hasError;

  // Setters
  void setOnlineStatus(bool isOnline) {
    if (_isOnline != isOnline) {
      _isOnline = isOnline;
      notifyListeners();
    }
  }

  void setLoading(bool isLoading) {
    if (_isLoading != isLoading) {
      _isLoading = isLoading;
      notifyListeners();
    }
  }

  void setCurrentUrl(String url) {
    if (_currentUrl != url) {
      _currentUrl = url;
      notifyListeners();
    }
  }

  void setPageTitle(String title) {
    if (_pageTitle != title) {
      _pageTitle = title;
      notifyListeners();
    }
  }

  void setLoadingProgress(double progress) {
    if (_loadingProgress != progress) {
      _loadingProgress = progress;
      notifyListeners();
    }
  }

  void setNavigationState({required bool canGoBack, required bool canGoForward}) {
    if (_canGoBack != canGoBack || _canGoForward != canGoForward) {
      _canGoBack = canGoBack;
      _canGoForward = canGoForward;
      notifyListeners();
    }
  }

  void setError(String message) {
    _errorMessage = message;
    _hasError = message.isNotEmpty;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = '';
    _hasError = false;
    notifyListeners();
  }

  // Initialize connectivity monitoring
  void initializeConnectivity() {
    Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      setOnlineStatus(results.isNotEmpty && !results.contains(ConnectivityResult.none));
    });
    
    // Check initial connectivity
    _checkConnectivity();
  }

  Future<void> _checkConnectivity() async {
    final connectivityResults = await Connectivity().checkConnectivity();
    setOnlineStatus(connectivityResults.isNotEmpty && !connectivityResults.contains(ConnectivityResult.none));
  }

  // Refresh current state
  void refresh() {
    notifyListeners();
  }

  // Reset all states
  void reset() {
    _isLoading = false;
    _currentUrl = '';
    _pageTitle = '';
    _loadingProgress = 0.0;
    _canGoBack = false;
    _canGoForward = false;
    _errorMessage = '';
    _hasError = false;
    notifyListeners();
  }
}
