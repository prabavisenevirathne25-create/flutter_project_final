import 'package:flutter_project_final/models/product.dart';
import 'package:flutter_project_final/services/product__firestore_service.dart';
import 'package:get/get.dart';

class ProductController extends GetxController {
  final RxList<Product> _allProducts = <Product>[].obs;
  final RxList<Product> _filteredProducts = <Product>[].obs;
  final RxList<Product> _featuredProducts = <Product>[].obs;
  final RxList<Product> _saleProducts = <Product>[].obs;
  final RxList<String> _categories = <String>[].obs;

  final RxBool _isLoading = false.obs;
  final RxBool _hasError = false.obs;

  final RxString _errorMessage = ''.obs;
  final RxString _selectedCategory = 'All'.obs;
  final RxString _searchQuery = ''.obs;
  final RxDouble _minPrice = 0.0.obs;
  final RxDouble _maxPrice = double.infinity.obs;

  // Getters
  List<Product> get allProducts => _allProducts;
  List<Product> get filteredProducts => _filteredProducts;
  List<Product> get featuredProducts => _featuredProducts;
  List<Product> get saleProducts => _saleProducts;
  List<String> get categories => _categories;
  bool get isLoading => _isLoading.value;
  bool get hasError => _hasError.value;
  String get errorMessage => _errorMessage.value;
  String get selectedCategory => _selectedCategory.value;
  String get searchQuery => _searchQuery.value;
  double get minPrice => _minPrice.value;
  double get maxPrice => _maxPrice.value;

  @override
  void onInit() {
    super.onInit();
    _selectedCategory.value = 'All';
    loadProducts();
  }

  Future<void> loadProducts() async {
    _isLoading.value = true;
    _hasError.value = false;

    try {
      final products = await ProductFirestoreService.getAllProducts();

      _allProducts.assignAll(products);
      _filteredProducts.assignAll(products);

      await _loadFeaturedProducts();
      await _loadSaleProducts();
      await _loadCategories();
    } catch (e) {
      _hasError.value = true;
      _errorMessage.value = 'Failed to load products. Please try again.';
      print('Error loading products. $e');

      _allProducts.clear();
      _filteredProducts.clear();
    } finally {
      _isLoading.value = false;
    }
  }

  // load featured product
  Future<void> _loadFeaturedProducts() async {
    try {
      final featured = await ProductFirestoreService.getFeaturedProducts();

      _featuredProducts.value = featured;
    } catch (e) {
      print('Error loading featured products: $e');
    }
  }

  // load sale products
  Future<void> _loadSaleProducts() async {
    try {
      final sale = await ProductFirestoreService.getSaleProducts();

      _saleProducts.value = sale;
    } catch (e) {
      print('Error loading sale productss: $e');
    }
  }

  // load categories
  Future<void> _loadCategories() async {
    try {
      final data = await ProductFirestoreService.getAllCategories();

      _categories.value = ['All', ...categories];
    } catch (e) {
      print('Error loading categories: $e');
    }
  }

  void filterByCategory(String category) {
    _selectedCategory.value = category;
    _applyFilters();
    update();
  }

  void searchProducts(String query) {
    _searchQuery.value = query;
    _applyFilters();
    update();
  }

  // Reset all filters
  void resetFilters() {
    _selectedCategory.value = 'All';
    _searchQuery.value = '';
    _minPrice.value = 0.0;
    _maxPrice.value = double.infinity;
    _filteredProducts.value = _allProducts;
    update(); // Notify GetBuilder widgets
  }

  //clear search
  void clearSearch() {
    _searchQuery.value = '';
    _applyFilters();
    update();
  }

  void _applyFilters() {
    List<Product> filtered = List.from(allProducts);

    // CATEGORY FILTER
    // Apply category filter
    if (_selectedCategory.value != 'All' &&
        _selectedCategory.value.isNotEmpty) {
      final selectedCat = _selectedCategory.value.toLowerCase();
      filtered = filtered.where((product) {
        final productCat = product.category.toLowerCase();

        // Handle special category mappings
        if (selectedCat == 'home & living' || selectedCat == 'home') {
          return productCat == 'home' || productCat == 'home & living';
        }
        if (selectedCat == 'sports & fitness' || selectedCat == 'sports') {
          return productCat == 'sports' || productCat == 'sports & fitness';
        }

        // Match exact category name or display name
        return productCat == selectedCat ||
            productCat.contains(selectedCat) ||
            selectedCat.contains(productCat);
      }).toList();
      print('Filtering by category: ${_selectedCategory.value}');
      print('Found ${filtered.length} products in category');
      print(
        'Available categories in products: ${_allProducts.map((p) => p.category).toSet()}',
      );
    } else {
      // "All" selected - show all products
      print('Showing all products: ${_allProducts.length}');
    }

    // Apply price range filter
    if (_minPrice.value > 0 || _maxPrice.value < double.infinity) {
      filtered = filtered.where((product) {
        final price = product.price;
        return price >= _minPrice.value && price <= _maxPrice.value;
      }).toList();
      print('Filtering by price range: $_minPrice - $_maxPrice');
      print('Found ${filtered.length} products in price range');
    }

    // SEARCH FILTER
    if (_searchQuery.value.isNotEmpty) {
      final query = _searchQuery.value.toLowerCase();

      filtered = filtered.where((product) {
        return product.name.toLowerCase().contains(query) ||
            product.description.toLowerCase().contains(query);
      }).toList();
    }

    _filteredProducts.value = filtered;
    print('Total filtered products: ${_filteredProducts.length}');
  }

  // Get products by category
  Future<List<Product>> getProductsByCategory(String category) async {
    try {
      return await ProductFirestoreService.getProductsByCategory(category);
    } catch (e) {
      print('Error getting products by category: $e');
      return [];
    }
  }

  // Search products in Firestore
  Future<List<Product>> searchProductsInFirestore(String searchTerm) async {
    try {
      return await ProductFirestoreService.searchProducts(searchTerm);
    } catch (e) {
      print('Error searching products: $e');
      return [];
    }
  }

  // Set price range filter
  void setPriceRange(double min, double max) {
    _minPrice.value = min;
    _maxPrice.value = max;
    _applyFilters();
    update(); // Notify
  }

  // Get product by ID
  Future<Product?> getProductById(String productId) async {
    try {
      return await ProductFirestoreService.getProductById(productId);
    } catch (e) {
      print('Error getting product by ID: $e');
      return null;
    }
  }

  // Refresh products
  Future<void> refreshProducts() async {
    await loadProducts();
  }

  // Clear filters
  void clearFilters() {
    _selectedCategory.value = 'All';
    _searchQuery.value = '';
    _filteredProducts.value = _allProducts;
  }

  // Get products for display
  List<Product> getDisplayProducts() {
    //if there's an activity search query, always show filtered results
    if (_searchQuery.value.isNotEmpty ||
        _minPrice.value > 0 ||
        _maxPrice.value < double.infinity) {
      return _filteredProducts;
    }
    // if 'All' is selected, show all products
    if (_selectedCategory.value == 'All') {
      return _allProducts;
    }

    // otherwise, show filtered products
    return _filteredProducts;
  }
}
