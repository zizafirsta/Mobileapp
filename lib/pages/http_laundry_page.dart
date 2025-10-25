import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'product_detail_page.dart';

class HttpLaundryPage extends StatefulWidget {
  const HttpLaundryPage({super.key});

  @override
  State<HttpLaundryPage> createState() => _HttpLaundryPageState();
}

class _HttpLaundryPageState extends State<HttpLaundryPage> {
  static const String baseUrl =
      'https://gangnam-laundry-api-production.up.railway.app';

  List<Map<String, dynamic>> apiProducts = [];
  List<Map<String, dynamic>> filteredProducts = [];
  bool isLoading = true;
  int? _tappedIndex;
  String? errorMessage;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadProducts();

    _searchController.addListener(() {
      final query = _searchController.text.toLowerCase();
      setState(() {
        filteredProducts = apiProducts
            .where((p) =>
                p['name'].toString().toLowerCase().contains(query) ||
                p['description'].toString().toLowerCase().contains(query))
            .toList();
      });
    });
  }

  Future<void> loadProducts() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await http.get(Uri.parse('$baseUrl/services'));
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        setState(() {
          apiProducts = data.cast<Map<String, dynamic>>();
          filteredProducts = apiProducts;
        });
      } else {
        errorMessage = 'Gagal memuat data (Status: ${response.statusCode})';
      }
    } catch (e) {
      errorMessage = 'Terjadi kesalahan: $e';
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int crossAxisCount = (MediaQuery.of(context).size.width ~/ 180).clamp(2, 4);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laundry Services (HTTP)'),
        centerTitle: true,
        backgroundColor: Colors.lightBlue,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: loadProducts,
          ),
        ],
      ),
      body: Column(
        children: [
          // 🔍 Search Bar
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari layanan laundry...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // 🧺 Grid List Produk
          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.lightBlue),
                  )
                : errorMessage != null
                    ? Center(child: Text(errorMessage!))
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredProducts.length,
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 3 / 4,
                        ),
                        itemBuilder: (context, index) {
                          final product = filteredProducts[index];
                          final bool isTapped = _tappedIndex == index;

                          return GestureDetector(
                            onTapDown: (_) =>
                                setState(() => _tappedIndex = index),
                            onTapUp: (_) {
                              Future.delayed(
                                  const Duration(milliseconds: 150), () {
                                setState(() => _tappedIndex = null);
                              });
                              Navigator.push(
                                context,
                                PageRouteBuilder(
                                  transitionDuration:
                                      const Duration(milliseconds: 450),
                                  pageBuilder: (context, animation,
                                          secondaryAnimation) =>
                                      ProductDetailPage(product: product),
                                  transitionsBuilder: (context, animation,
                                      secondaryAnimation, child) {
                                    final fade = CurvedAnimation(
                                      parent: animation,
                                      curve: Curves.easeInOut,
                                    );
                                    return FadeTransition(
                                        opacity: fade, child: child);
                                  },
                                ),
                              );
                            },
                            onTapCancel: () =>
                                setState(() => _tappedIndex = null),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                              transform:
                                  Matrix4.identity()..scale(isTapped ? 1.05 : 1.0),
                              decoration: BoxDecoration(
                                color: isTapped
                                    ? Colors.lightBlue.shade300
                                    : Colors.lightBlue.shade100,
                                borderRadius:
                                    BorderRadius.circular(isTapped ? 24 : 12),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Hero(
                                    tag: product['id'].toString(),
                                    child: Icon(
                                      Icons.local_laundry_service,
                                      size: isTapped ? 60 : 50,
                                      color: isTapped
                                          ? Colors.white
                                          : Colors.blueGrey.shade700,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    product['name'] ?? 'Tanpa nama',
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: isTapped ? 18 : 16,
                                      color: isTapped
                                          ? Colors.white
                                          : Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    "Rp ${product['price'] ?? '-'}",
                                    style: TextStyle(
                                      color: isTapped
                                          ? Colors.white70
                                          : Colors.blue,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Durasi: ${product['duration'] ?? '-'}",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isTapped
                                          ? Colors.white70
                                          : Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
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
