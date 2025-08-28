import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../product/ProductDetailScreen.dart';
import '../providers/cart_provider.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  List products = [];
  List categories = [];
  bool isLoading = false;
  int limit = 20;
  int skip = 0;
  bool hasMore = true;
  String? selectedCategory = "All";
  String searchQuery = "";
  String sortBy = "none";

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    fetchCategories();
    fetchProducts();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          !isLoading &&
          hasMore) {
        fetchProducts();
      }
    });
  }

  Future<void> fetchCategories() async {
    final response =
        await http.get(Uri.parse("https://dummyjson.com/products/categories"));
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      setState(() {
        categories = ["All", ...data.map((c) => c.toString())];
      });
    }
  }

  Future<void> fetchProducts({bool reset = false}) async {
    if (isLoading) return;

    setState(() => isLoading = true);

    if (reset) {
      products.clear();
      skip = 0;
      hasMore = true;
    }

    String url;

    if (searchQuery.isNotEmpty) {
      url =
          "https://dummyjson.com/products/search?q=$searchQuery&limit=$limit&skip=$skip";
    } else if (selectedCategory != null && selectedCategory != "All") {
      url =
          "https://dummyjson.com/products/category/${selectedCategory!.toLowerCase()}?limit=$limit&skip=$skip";
    } else {
      url = "https://dummyjson.com/products?limit=$limit&skip=$skip";
    }

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List newProducts = data["products"] ?? [];

      setState(() {
        products.addAll(newProducts);
        skip += limit;
        if (newProducts.length < limit) hasMore = false;
      });

      applySorting();
    }

    setState(() => isLoading = false);
  }

  void applySorting() {
    setState(() {
      if (sortBy == "price_asc") {
        products.sort((a, b) => a["price"].compareTo(b["price"]));
      } else if (sortBy == "price_desc") {
        products.sort((a, b) => b["price"].compareTo(a["price"]));
      } else if (sortBy == "rating_desc") {
        products.sort((a, b) => b["rating"].compareTo(a["rating"]));
      } else if (sortBy == "rating_asc") {
        products.sort((a, b) => a["rating"].compareTo(b["rating"]));
      }
    });
  }

  void onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      setState(() => searchQuery = query);
      fetchProducts(reset: true);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 🌟 Gradient AppBar
      appBar: AppBar(
        backgroundColor: Colors.green.shade700,
        title: const Text("Supermarket"),
        centerTitle: true,
        elevation: 5,
        actions: [
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_cart),
                    onPressed: () => Navigator.pushNamed(context, "/cart"),
                  ),
                  if (cart.totalQuantity > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          "${cart.totalQuantity}",
                          style: const TextStyle(
                              color: Colors.white, fontSize: 12),
                        ),
                      ),
                    ),
                ],
              );
            },
          )
        ],
      ),

      body: Column(
        children: [
          // 🔎 Search Bar
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              onChanged: onSearchChanged,
              decoration: InputDecoration(
                hintText: "Search products...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey.shade200,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // 🔽 Category & Sort
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey.shade200,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    value: selectedCategory,
                    items: categories
                        .map((c) => DropdownMenuItem(
                            value: c.toString(), child: Text(c.toString())))
                        .toList(),
                    onChanged: (value) {
                      setState(() => selectedCategory = value);
                      fetchProducts(reset: true);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: sortBy,
                  items: const [
                    DropdownMenuItem(value: "none", child: Text("Sort: None")),
                    DropdownMenuItem(value: "price_asc", child: Text("Price ↑")),
                    DropdownMenuItem(value: "price_desc", child: Text("Price ↓")),
                    DropdownMenuItem(value: "rating_asc", child: Text("Rating ↑")),
                    DropdownMenuItem(value: "rating_desc", child: Text("Rating ↓")),
                  ],
                  onChanged: (value) {
                    setState(() => sortBy = value!);
                    applySorting();
                  },
                ),
              ],
            ),
          ),

          // 📦 Product Grid
          Expanded(
            child: products.isEmpty && !isLoading
                ? const Center(child: Text("No products found"))
                : ListView.builder(
                    controller: _scrollController,
                    itemCount: products.length + (hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index >= products.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }

                      final product = products[index];
                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        elevation: 4,
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              product["thumbnail"] ?? "",
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                            ),
                          ),
                          title: Text(
                            product["title"],
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          subtitle: Text(
                            "Rs ${product["price"]}",
                            style: TextStyle(
                                color: Colors.green.shade700,
                                fontWeight: FontWeight.w500),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.add_shopping_cart,
                                color: Colors.green),
                            onPressed: () {
                              Provider.of<CartProvider>(context, listen: false)
                                  .addItem(
                                product["id"].toString(),
                                product["title"].toString(),
                                product["thumbnail"] ?? "",
                                (product["price"] as num).toDouble(),
                              );
                            },
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ProductDetailScreen(product: product),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
