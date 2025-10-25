import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'product_detail_page.dart';

class DioLaundryPage extends StatefulWidget {
  const DioLaundryPage({super.key});

  @override
  State<DioLaundryPage> createState() => _DioLaundryPageState();
}

class _DioLaundryPageState extends State<DioLaundryPage> {
  List<Map<String, dynamic>> products = [];
  bool isLoading = true;
  String? errorMessage;
  double progress = 0.0;

  static const String baseUrl =
      'https://gangnam-laundry-api-production.up.railway.app';

  @override
  void initState() {
    super.initState();
    fetchProductsWithProgress();
  }

  Future<void> fetchProductsWithProgress() async {
    final dio = Dio();
    setState(() {
      isLoading = true;
      errorMessage = null;
      progress = 0;
    });

    try {
      final response = await dio.get(
        '$baseUrl/services',
        onReceiveProgress: (received, total) {
          if (total != -1) {
            setState(() {
              progress = received / total;
            });
          }
        },
      );

      if (response.statusCode == 200) {
        final List data = response.data;
        setState(() {
          products = data.cast<Map<String, dynamic>>();
        });
      } else {
        setState(() {
          errorMessage = 'Gagal memuat data. Status: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Terjadi kesalahan: $e';
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  // 🩵 Widget banner biru di atas
  Widget _buildInfoBanner() {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.blue.withOpacity(0.1),
      child: Row(
        children: const [
          Icon(Icons.info_outline, size: 18, color: Colors.blue),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Menampilkan progress pitching (download tracking) menggunakan Dio',
              style: TextStyle(fontSize: 12, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  // 🩵 Widget progress bar
  Widget _buildProgressBar() {
    if (progress > 0 && progress < 1) {
      return Column(
        children: [
          LinearProgressIndicator(value: progress),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              'Downloading: ${(progress * 100).toStringAsFixed(0)}%',
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      );
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laundry DIO'),
        centerTitle: true,
        backgroundColor: Colors.lightBlue,
      ),
      body: Column(
        children: [
          _buildInfoBanner(),
          _buildProgressBar(),

          // 🔹 Tombol Fetch ulang
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ElevatedButton.icon(
              onPressed: fetchProductsWithProgress,
              icon: const Icon(Icons.cloud_download),
              label: const Text('Fetch with Progress'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.lightBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // 🔹 Konten produk
          Expanded(
            child: isLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(value: progress),
                        const SizedBox(height: 12),
                        Text('${(progress * 100).toStringAsFixed(0)}%'),
                      ],
                    ),
                  )
                : errorMessage != null
                    ? Center(child: Text(errorMessage!))
                    : products.isEmpty
                        ? const Center(
                            child: Text('Tidak ada produk ditemukan'),
                          )
                        : Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: GridView.builder(
                              itemCount: products.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 3 / 4,
                              ),
                              itemBuilder: (context, index) {
                                final product = products[index];
                                return GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            ProductDetailPage(product: product),
                                      ),
                                    );
                                  },
                                  child: Card(
                                    color: Colors.lightBlue.shade100,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.local_laundry_service,
                                            size: 50, color: Colors.blueAccent),
                                        const SizedBox(height: 10),
                                        Text(
                                          product['name'] ?? 'Tanpa Nama',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Rp ${product['price']}',
                                          style: const TextStyle(
                                              color: Colors.black54),
                                        ),
                                        Text(
                                          product['duration'] ?? '-',
                                          style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.black54),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}
