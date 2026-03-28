import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../controllers/product_controller.dart';
import '../controllers/theme_controller.dart';
import '../models/product.dart';

class CommerceHomeScreen extends StatefulWidget {
  const CommerceHomeScreen({super.key});

  @override
  State<CommerceHomeScreen> createState() => _CommerceHomeScreenState();
}

class _CommerceHomeScreenState extends State<CommerceHomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final List<String> _categories = ['Todos', 'Electronics', 'Jewelery', "Men's Clothing", "Women's Clothing"];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductController>().searchProducts("");
    });
  }

  @override
  Widget build(BuildContext context) {
    final productController = context.watch<ProductController>();
    final themeController = context.watch<ThemeController>();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      decoration: BoxDecoration(gradient: themeController.backgroundGradient),
      child: Column(
        children: [
          // Barra superior con botón de tema
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 40, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: themeController.isDarkMode ? Colors.grey[850] : Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      onSubmitted: (query) => productController.searchProducts(query),
                      decoration: const InputDecoration(
                        hintText: 'Buscar en EcoShop...',
                        prefixIcon: Icon(Icons.search),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 15),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  icon: Icon(themeController.isDarkMode ? Icons.light_mode : Icons.dark_mode),
                  onPressed: () => themeController.toggleTheme(),
                ),
              ],
            ),
          ),

          // Selector de Categorías con Temas Dinámicos
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final cat = _categories[index];
                final isSelected = themeController.currentCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        themeController.setCategory(cat);
                        productController.searchProducts(cat == 'Todos' ? "" : cat);
                      }
                    },
                  ),
                );
              },
            ),
          ),
          
          Expanded(
            child: productController.isLoading
                ? const Center(child: CircularProgressIndicator())
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.7,
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                    ),
                    itemCount: productController.products.length,
                    itemBuilder: (context, index) {
                      final product = productController.products[index];
                      return _buildProductCard(context, product);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, Product product) {
    final themeController = context.read<ThemeController>();
    return Container(
      decoration: BoxDecoration(
        color: themeController.isDarkMode ? Colors.grey[900] : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Center(child: Image.network(product.image, fit: BoxFit.contain)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                Text(
                  '\$${product.price}',
                  style: GoogleFonts.poppins(
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
