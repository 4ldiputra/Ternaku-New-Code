import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/session_service.dart';
import '../services/data_service.dart'; 
import '../models/marketplace_model.dart'; // <--- Menggunakan MarketplaceModel

class _User {
  final int id;
  final String username;
  final String email;
  final String role;
  _User({required this.id, required this.username, required this.email, required this.role});
}

class AppState extends ChangeNotifier {
  bool _isLoggedIn = false;
  _User? _currentUser;
  
  // Ubah tipe List ke MarketplaceModel
  final List<MarketplaceModel> _products = [];
  final List<MarketplaceModel> _bookmarks = []; 
  
  bool get isLoggedIn => _isLoggedIn;
  _User? get currentUser => _currentUser;
  // Ubah tipe List di getter
  List<MarketplaceModel> get products => _products; 
  List<MarketplaceModel> get bookmarks => _bookmarks;

  String get userName {
    return _currentUser?.username ?? 'Pengunjung';
  } 

  AppState() {
    initializeState();
  }

  Future<void> initializeState() async {
    _isLoggedIn = await SessionService.isLoggedIn();
    
    await loadMarketplaceData(); 

    if (_isLoggedIn) {
      final userName = await SessionService.getUserName();
      final userEmail = await SessionService.getUserEmail();
      final userId = await SessionService.getUserId();
      final userRole = await SessionService.getUserType();
      
      _currentUser = _User(
        id: userId,
        username: userName,
        email: userEmail,
        role: userRole ?? 'peternak', 
      );
    }
    notifyListeners();
  }
  
  Future<void> loadMarketplaceData() async {
    try {
      
      // Menggunakan DataService.getMarketplaceData() yang sudah diperbaiki
      final marketplaceResult = await DataService.getMarketplaceData(); 

      if (marketplaceResult['success'] && marketplaceResult['data'] is List) {
        _products.clear();
        
        // Casting ke List<MarketplaceModel>
        _products.addAll(marketplaceResult['data'].cast<MarketplaceModel>());
        
        print('✅ Marketplace data loaded. Count: ${_products.length}');
        
      } else {
        print('❌ Failed to load marketplace data: ${marketplaceResult['message']}');
        _products.clear();
      }
      
    } catch (e) {
      print('🚨 Exception during loading marketplace data: $e');
      _products.clear();
    }
    notifyListeners();
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    final result = await AuthService.loginUniversal(
      username: username,
      password: password,
    );

    if (result['success'] == true) {
      await initializeState(); 
      return {'success': true, 'message': result['message']};
    }
    return {'success': false, 'message': result['message'] ?? 'Login gagal'};
  }

  void logout() async {
    await AuthService.logout(); 
    
    _currentUser = null;
    _isLoggedIn = false;
    _bookmarks.clear();
    notifyListeners();
  }

  
  // Ubah tipe parameter menjadi MarketplaceModel
  void toggleBookmark(MarketplaceModel product) {
    if (!_isLoggedIn) return;
    
    if (isBookmarked(product)) {
      _bookmarks.removeWhere((item) => item.ternakId == product.ternakId);
    } else {
      _bookmarks.add(product);
    }
    notifyListeners();
  }

  // Ubah tipe parameter menjadi MarketplaceModel
  bool isBookmarked(MarketplaceModel product) {
    return _bookmarks.any((item) => item.ternakId == product.ternakId);
  }
}