import 'package:flutter/material.dart';
import 'package:crypto_app/services/crypto_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CryptoProvider with ChangeNotifier {
  final CryptoService _cryptoService = CryptoService();
  List<dynamic> _coins = [];
  List<dynamic> _filteredCoins = [];
  List<String> _favorites = []; // Change to non-final
  String _searchQuery = '';
  String _filterSymbol = '';

  CryptoProvider() {
    _loadFavorites();
  }

  List<dynamic> get coins => _filteredCoins.isEmpty && _searchQuery.isEmpty && _filterSymbol.isEmpty ? _coins : _filteredCoins;
  List<String> get favorites => _favorites;
  List<dynamic> get favoriteCoins => _coins.where((coin) => _favorites.contains(coin['id'])).toList();
  String get searchQuery => _searchQuery;
  String get filterSymbol => _filterSymbol;

  Future<void> fetchCoins() async {
    try {
      _coins = await _cryptoService.fetchPopularCoins();
      applyFilters();
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  void applyFilters() {
    _filteredCoins = _coins.where((coin) {
      final matchesSearch = _searchQuery.isEmpty || coin['name'].toLowerCase().contains(_searchQuery.toLowerCase()) || coin['symbol'].toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesFilter = _filterSymbol.isEmpty || coin['symbol'].toLowerCase() == _filterSymbol.toLowerCase();
      return matchesSearch && matchesFilter;
    }).toList();
    notifyListeners();
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    applyFilters();
  }

  void updateFilterSymbol(String symbol) {
    _filterSymbol = symbol;
    applyFilters();
  }

  void toggleFavorite(String id) {
    if (_favorites.contains(id)) {
      _favorites.remove(id);
    } else {
      _favorites.add(id);
    }
    _saveFavorites(); // Save favorites after toggling
    notifyListeners();
  }

  bool isFavorite(String id) => _favorites.contains(id);

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    _favorites = prefs.getStringList('favorites') ?? [];
    notifyListeners();
  }

  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setStringList('favorites', _favorites);
  }
}
