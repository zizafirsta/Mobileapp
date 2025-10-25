import 'dart:convert';
import 'package:http/http.dart' as http;

class HttpService {
  /// URL dasar API Railway kamu
  static const String baseUrl =
      'https://gangnam-laundry-api-production.up.railway.app';

  /// Ambil daftar layanan laundry
  static Future<List<Map<String, dynamic>>> fetchServices() async {
    print('🟦 [HTTP] Mengambil daftar layanan dari Gangnam Laundry API...');
    try {
      final response = await http.get(Uri.parse('$baseUrl/services'));

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);

        print('✅ Berhasil! Jumlah layanan: ${data.length}');
        print('==============================');
        for (var i = 0; i < data.length; i++) {
          final s = data[i];
          print(
              '🧺 [${s['id']}] ${s['name']} — Rp${s['price']} (${s['duration']})');
        }
        print('==============================');

        return data.map((s) => s as Map<String, dynamic>).toList();
      } else {
        print('⚠️ Gagal mengambil data. Status code: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('❌ Terjadi error: $e');
      return [];
    }
  }

  /// Ambil detail layanan berdasarkan ID
  static Future<Map<String, dynamic>?> fetchServiceById(int id) async {
    print('🔍 [HTTP] Mengambil detail layanan ID $id...');
    try {
      final response = await http.get(Uri.parse('$baseUrl/services/$id'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        print('✅ Detail layanan: ${data['name']} — Rp${data['price']}');
        return data;
      } else {
        print('⚠️ Gagal mengambil detail layanan. Status: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('❌ Error mengambil detail layanan: $e');
      return null;
    }
  }

  /// ✅ Alias agar kompatibel dengan AsyncLaundryPage
  static Future<List<Map<String, dynamic>>> fetchProducts() async {
    return await fetchServices();
  }
}
