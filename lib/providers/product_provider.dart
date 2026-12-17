import 'package:flutter/foundation.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';

/// Manages the product catalogue and category filter.
/// Currently powered by in-memory mock data.
/// Replace [_loadMockData] with a Firestore stream in Phase 5.
class ProductProvider extends ChangeNotifier {
  List<ProductModel> _allProducts = [];
  List<CategoryModel> _categories = [];
  String _selectedCategoryId = ''; // empty = show all
  String _searchQuery = '';
  bool _isLoading = false;
  String? _error;

  // ── Getters ───────────────────────────────────────────────────────────────
  List<CategoryModel> get categories => _categories;
  String get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Products filtered by the active category and search query.
  List<ProductModel> get filteredProducts {
    var products = _allProducts;

    // Category filter
    if (_selectedCategoryId.isNotEmpty) {
      products =
          products.where((p) => p.categoryId == _selectedCategoryId).toList();
    }

    // Search filter
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      products = products
          .where(
            (p) =>
                p.name.toLowerCase().contains(q) ||
                p.description.toLowerCase().contains(q),
          )
          .toList();
    }

    return products;
  }

  /// All available products (not filtered).
  List<ProductModel> get allProducts => _allProducts;

  /// Find a single product by ID.
  ProductModel? findById(String id) {
    try {
      return _allProducts.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  // ── Initialization ────────────────────────────────────────────────────────

  /// Call once at app start (or when the home screen mounts).
  Future<void> init() async {
    if (_allProducts.isNotEmpty) return; // already loaded
    await _loadMockData();
  }

  Future<void> _loadMockData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    // Simulate a small async delay (mimics a network call).
    await Future<void>.delayed(const Duration(milliseconds: 400));

    _categories = MockCategories.all;
    _allProducts = MockProducts.all;

    _isLoading = false;
    notifyListeners();
  }

  // ── Category selection ────────────────────────────────────────────────────

  void selectCategory(String categoryId) {
    if (_selectedCategoryId == categoryId) {
      _selectedCategoryId = ''; // tap again to deselect (show all)
    } else {
      _selectedCategoryId = categoryId;
    }
    notifyListeners();
  }

  void clearCategoryFilter() {
    _selectedCategoryId = '';
    notifyListeners();
  }

  // ── Search ────────────────────────────────────────────────────────────────

  void updateSearch(String query) {
    _searchQuery = query.trim();
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }

  // ── Owner: toggle availability ────────────────────────────────────────────

  void toggleAvailability(String productId) {
    final index = _allProducts.indexWhere((p) => p.id == productId);
    if (index == -1) return;
    _allProducts[index] =
        _allProducts[index].copyWith(isAvailable: !_allProducts[index].isAvailable);
    notifyListeners();
  }

  // ── Owner: add / update product (local mock) ──────────────────────────────

  void addProduct(ProductModel product) {
    _allProducts = [..._allProducts, product];
    notifyListeners();
  }

  void updateProduct(ProductModel updated) {
    final index = _allProducts.indexWhere((p) => p.id == updated.id);
    if (index == -1) return;
    _allProducts[index] = updated;
    notifyListeners();
  }

  void removeProduct(String productId) {
    _allProducts = _allProducts.where((p) => p.id != productId).toList();
    notifyListeners();
  }
}
