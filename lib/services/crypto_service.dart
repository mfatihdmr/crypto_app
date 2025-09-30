import 'dart:convert';
import 'package:http/http.dart' as http;

class CryptoService {
  final String _baseUrl = 'https://api.coingecko.com/api/v3';

  // Popüler coin'lerin listesini almak için method
  Future<List<dynamic>> fetchPopularCoins() async {
    // Tüm coinleri çekmek için per_page değerini çok yüksek yapıyoruz
    final response = await http.get(Uri.parse('$_baseUrl/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=250&page=1'));
    if (response.statusCode == 200) {
      print('Veri: \${response.body}');
      return json.decode(response.body);
    } else {
      throw Exception('Veri çekme başarısız oldu');
    }
  }
}
