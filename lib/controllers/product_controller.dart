import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class ProductController extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Product> _products = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> searchProducts(String query) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await _apiService.searchProducts(query);
    } catch (e) {
      _errorMessage = "Error al cargar productos. Inténtalo de nuevo.";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void addToCart(BuildContext context, Product product) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.title} añadido al carrito'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
