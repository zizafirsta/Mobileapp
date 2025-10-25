import 'package:dio/dio.dart';

class DioService {
  static const String baseUrl =
      'https://gangnam-laundry-api-production.up.railway.app/services'; // pastikan endpoint sesuai

  static Future<List<Map<String, dynamic>>> fetchProductsWithProgress(
      Function(double) onProgress) async {
    final dio = Dio();
    try {
      final response = await dio.get(
        baseUrl,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            onProgress(received / total);
          }
        },
      );

      // ✅ Pastikan data berupa list JSON
      if (response.data is List) {
        return List<Map<String, dynamic>>.from(response.data);
      } else {
        print('❌ Data bukan list: ${response.data}');
        return [];
      }
    } catch (e) {
      print('❌ Dio Error: $e');
      return [];
    }
  }

  static Future<void> testDioPerformance() async {
    final dio = Dio();
    final stopwatch = Stopwatch()..start();
    print('🟣 [DIO] Starting request...');
    try {
      final response = await dio.get(baseUrl);
      stopwatch.stop();

      print('==============================');
      print('🌐 DIO TEST RESULT');
      print('Status Code : ${response.statusCode}');
      print('Response Time: ${stopwatch.elapsedMilliseconds} ms');
      print('Data Length  : ${(response.data as List).length}');
      print('==============================');
    } catch (e) {
      stopwatch.stop();
      print('❌ DIO Error: $e');
    }
  }
}
