import 'package:flutter/material.dart';
import '../services/http_service.dart';
import 'product_detail_page.dart';

class AsyncLaundryPage extends StatefulWidget {
  final bool useAsyncAwait;

  const AsyncLaundryPage({super.key, required this.useAsyncAwait});

  @override
  State<AsyncLaundryPage> createState() => _AsyncLaundryPageState();
}

class _AsyncLaundryPageState extends State<AsyncLaundryPage> {
  bool isLoading = false;
  String errorMessage = '';
  List<Map<String, dynamic>> produkList = [];
  int? _tappedIndex; // 🔹 Tambahan: untuk animasi tap

  // ======================================================
  // Versi async–await
  // ======================================================
  Future<void> _loadDataAsyncAwait() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    final stopwatch = Stopwatch()..start();
    try {
      final data = await HttpService.fetchProducts();
      setState(() {
        produkList = data;
      });

      print('✅ [Async–Await] Waktu respon: ${stopwatch.elapsedMilliseconds} ms');
    } catch (e) {
      setState(() {
        errorMessage = 'Terjadi error: $e';
      });
    } finally {
      stopwatch.stop();
      setState(() => isLoading = false);
    }
  }

  // ======================================================
  // Versi callback chaining
  // ======================================================
  void _loadDataCallback() {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    final stopwatch = Stopwatch()..start();
    HttpService.fetchProducts().then((data) {
      setState(() {
        produkList = data;
        isLoading = false;
      });

      print('✅ [Callback] Waktu respon: ${stopwatch.elapsedMilliseconds} ms');
    }).catchError((e) {
      setState(() {
        errorMessage = 'Terjadi error: $e';
        isLoading = false;
      });
    });
  }

  @override
  void initState() {
    super.initState();
    widget.useAsyncAwait ? _loadDataAsyncAwait() : _loadDataCallback();
  }

  @override
  Widget build(BuildContext context) {
    final mode = widget.useAsyncAwait ? 'Async–Await' : 'Callback Chaining';
    int crossAxisCount = (MediaQuery.of(context).size.width ~/ 180).clamp(2, 4);

    return Scaffold(
      appBar: AppBar(
        title: Text('Layanan Laundry ($mode)'),
        centerTitle: true,
        backgroundColor: Colors.lightBlue,
      ),
      body: Column(
        children: [
          _buildInfoBanner(mode),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator(color: Colors.lightBlue))
                : errorMessage.isNotEmpty
                    ? Center(child: Text(errorMessage))
                    : produkList.isEmpty
                        ? const Center(child: Text('Belum ada data layanan.'))
                        : _buildGridProduk(crossAxisCount),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.useAsyncAwait ? _loadDataAsyncAwait : _loadDataCallback,
        icon: const Icon(Icons.refresh),
        label: const Text('Muat Ulang'),
      ),
    );
  }

  Widget _buildInfoBanner(String mode) {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.blue.withOpacity(0.1),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 18, color: Colors.blue),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Menampilkan hasil dari endpoint /services menggunakan $mode',
              style: const TextStyle(fontSize: 12, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  // ======================================================
  // Tampilan GRID (disamakan dengan HttpLaundryPage)
  // ======================================================
  Widget _buildGridProduk(int crossAxisCount) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: produkList.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 3 / 4,
      ),
      itemBuilder: (context, index) {
        final produk = produkList[index];
        final bool isTapped = _tappedIndex == index;

        return GestureDetector(
          onTapDown: (_) => setState(() => _tappedIndex = index),
          onTapUp: (_) {
            Future.delayed(const Duration(milliseconds: 150), () {
              setState(() => _tappedIndex = null);
            });

            Navigator.push(
              context,
              PageRouteBuilder(
                transitionDuration: const Duration(milliseconds: 450),
                pageBuilder: (context, animation, secondaryAnimation) =>
                    ProductDetailPage(product: produk),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  final fade = CurvedAnimation(parent: animation, curve: Curves.easeInOut);
                  return FadeTransition(opacity: fade, child: child);
                },
              ),
            );
          },
          onTapCancel: () => setState(() => _tappedIndex = null),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            transform: Matrix4.identity()..scale(isTapped ? 1.05 : 1.0),
            decoration: BoxDecoration(
              color: isTapped
                  ? Colors.lightBlue.shade300
                  : Colors.lightBlue.shade100,
              borderRadius: BorderRadius.circular(isTapped ? 24 : 12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Hero(
                  tag: produk['id'].toString(),
                  child: Icon(
                    Icons.local_laundry_service,
                    size: isTapped ? 60 : 50,
                    color: isTapped ? Colors.white : Colors.blueGrey.shade700,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  produk['name'] ?? 'Tanpa nama',
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: isTapped ? 18 : 16,
                    color: isTapped ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Rp ${produk['price'] ?? '-'}",
                  style: TextStyle(
                    color: isTapped ? Colors.white70 : Colors.blue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Durasi: ${produk['duration'] ?? '-'}",
                  style: TextStyle(
                    fontSize: 12,
                    color: isTapped ? Colors.white70 : Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
