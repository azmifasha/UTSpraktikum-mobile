import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;

class HadisService {
  static const String baseUrl = 'https://api.hadith.gading.dev/books/muslim';

  Future<Map<String, dynamic>> fetchRandomHadis() async {
    try {
      // Generate random number between 1-300
      final random = Random();
      final randomNumber = random.nextInt(300) + 1;

      final response = await http
          .get(
        Uri.parse('$baseUrl?range=$randomNumber-$randomNumber'),
      )
          .timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Koneksi timeout. Coba lagi.');
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['data'] != null &&
            data['data']['hadiths'] != null &&
            data['data']['hadiths'].isNotEmpty) {
          final hadis = data['data']['hadiths'][0];

          return {
            'number': hadis['number']?.toString() ?? '',
            'arab': hadis['arab'] ?? '',
            'id': hadis['id'] ?? '',
          };
        } else {
          throw Exception('Data hadis tidak ditemukan');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Gagal memuat hadis: $e');
    }
  }
}
