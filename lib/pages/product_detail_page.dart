import 'package:flutter/material.dart';

class ProductDetailPage extends StatelessWidget {
  final Map<String, dynamic> product;

  const ProductDetailPage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final String name = product['name'] ?? 'Tanpa Nama';
    final String? imageUrl = product['image'];
    final String description =
        product['description'] ?? 'Deskripsi tidak tersedia.';
    final String price = product['price'] != null
        ? 'Rp ${product['price']}'
        : 'Harga tidak tersedia';
    final String duration =
        product['duration'] ?? 'Durasi tidak diketahui';

    final bool hasImage = imageUrl != null &&
        imageUrl.isNotEmpty &&
        imageUrl.startsWith('http');

    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        backgroundColor: Colors.lightBlue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Gambar atau ikon hero
            Hero(
              tag: product['id'].toString(),
              child: hasImage
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.network(
                        imageUrl,
                        height: 250,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.broken_image,
                          size: 120,
                          color: Colors.grey,
                        ),
                      ),
                    )
                  : Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.lightBlue.shade100,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.local_laundry_service,
                        size: 100,
                        color: Colors.blueAccent,
                      ),
                    ),
            ),
            const SizedBox(height: 25),

            // Nama Produk
            Text(
              name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            // Harga & Durasi
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.attach_money, color: Colors.green.shade700, size: 22),
                const SizedBox(width: 4),
                Text(
                  price,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 16),
                const Icon(Icons.timer, color: Colors.blueAccent, size: 20),
                const SizedBox(width: 4),
                Text(
                  duration,
                  style: const TextStyle(fontSize: 16, color: Colors.black87),
                ),
              ],
            ),

            const SizedBox(height: 25),

            // Deskripsi
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Deskripsi:",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey.shade700,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              description,
              textAlign: TextAlign.justify,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black87,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 30),

            // Tombol Aksi (misal nanti tambah fitur order)
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Fitur order belum tersedia 😅'),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.lightBlue,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.shopping_cart_outlined),
              label: const Text(
                'Pesan Sekarang',
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
