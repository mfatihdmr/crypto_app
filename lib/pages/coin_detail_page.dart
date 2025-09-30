import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class CoinDetailPage extends StatefulWidget {
  final String coinId;
  final String coinName;
  const CoinDetailPage({super.key, required this.coinId, required this.coinName});

  @override
  _CoinDetailPageState createState() => _CoinDetailPageState();
}

class _CoinDetailPageState extends State<CoinDetailPage> {
  List<FlSpot> _spots = [];
  bool _loading = true;
  double _marketCap = 0.0;
  double _volume24h = 0.0;
  double _priceChange24h = 0.0;
  String? _coinImageUrl;
  double _priceChange7d = 0.0;
  double _priceChange30d = 0.0;
  double _priceChange1y = 0.0;
  double _circulatingSupply = 0.0;
  double? _totalSupply; // Can be null
  double? _maxSupply; // Can be null

  Future<void> fetchData() async {
    try {
      // Her iki API çağrısını da aynı anda başlat
      await Future.wait([
        fetchHistory(),
        fetchMarketData(),
      ]);
    } catch (e) {
      // Hata durumunda konsola yazdır ve kullanıcıya bir mesaj gösterilebilir
      print('Veri çekme sırasında hata oluştu: $e');
      // İsteğe bağlı: Kullanıcıya hata mesajı göstermek için bir state değişkeni ayarlanabilir
    } finally {
      // Her iki çağrı da tamamlandıktan veya hata oluştuktan sonra loading durumunu güncelle
      if (mounted) { // Widget hala ağaçtaysa setState çağır
        setState(() {
          _loading = false;
        });
      }
    }
  }

  Future<void> fetchHistory() async {
    // URL'deki gereksiz tırnak işaretlerini kaldır
    final url = 'https://api.coingecko.com/api/v3/coins/${widget.coinId}/market_chart?vs_currency=usd&days=7';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final prices = data['prices'] as List;
        if (mounted) {
          setState(() {
            _spots = prices.asMap().entries.map((e) => FlSpot(e.key.toDouble(), (e.value[1] as num).toDouble())).toList();
          });
        }
      } else {
        // API'den hata kodu dönerse
        print('fetchHistory Hata Kodu: ${response.statusCode}');
        throw Exception('Geçmiş verileri çekilemedi');
      }
    } catch (e) {
      print('fetchHistory Hatası: $e');
      rethrow; // Hatayı fetchData'ya ilet
    }
  }

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchMarketData() async {
    print('Fetching market data for: ${widget.coinId}'); // coinId'yi logla
    // Ekstra verileri almak için API endpoint'ini kontrol edin, gerekirse parametre ekleyin.
    // Genellikle /coins/{id} endpoint'i market_data=true ile birçok bilgiyi zaten içerir.
    final url = 'https://api.coingecko.com/api/v3/coins/${widget.coinId}?localization=false&tickers=false&market_data=true&community_data=false&developer_data=false&sparkline=true';
    try {
      final response = await http.get(Uri.parse(url));
      print('Market Data API Response Status: ${response.statusCode}'); // Status kodunu logla
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('Market Data API Raw Data: $data'); // Gelen tüm veriyi logla
        if (mounted) {
          setState(() {
            _marketCap = (data['market_data']?['market_cap']?['usd'] ?? 0.0).toDouble();
            _volume24h = (data['market_data']?['total_volume']?['usd'] ?? 0.0).toDouble();
            _priceChange24h = (data['market_data']?['price_change_percentage_24h'] ?? 0.0).toDouble();
            _coinImageUrl = data['image']?['large'];
            _priceChange7d = (data['market_data']?['price_change_percentage_7d_in_currency']?['usd'] ?? 0.0).toDouble();
            _priceChange30d = (data['market_data']?['price_change_percentage_30d_in_currency']?['usd'] ?? 0.0).toDouble();
            _priceChange1y = (data['market_data']?['price_change_percentage_1y_in_currency']?['usd'] ?? 0.0).toDouble();
            _circulatingSupply = (data['market_data']?['circulating_supply'] ?? 0.0).toDouble();
            _totalSupply = (data['market_data']?['total_supply'] as num?)?.toDouble();
            _maxSupply = (data['market_data']?['max_supply'] as num?)?.toDouble();

            // Sparkline verisini de alalım (7 günlük)
            final sparklinePrices = data['market_data']?['sparkline_7d']?['price'] as List?;
            if (sparklinePrices != null) {
              _spots = sparklinePrices.asMap().entries.map((e) => FlSpot(e.key.toDouble(), (e.value as num).toDouble())).toList();
            } else {
              // fetchHistory'den gelen _spots'u kullanmaya devam et veya boş bırak
              // Eğer sparkline_7d yoksa, fetchHistory'nin _spots'u zaten grafiği çizecektir.
            }
          });
        }
      } else {
        print('fetchMarketData Error: Status Code ${response.statusCode}, Body: ${response.body}');
        throw Exception('Piyasa verileri çekilemedi');
      }
    } catch (e) {
      print('fetchMarketData Exception: $e');
      rethrow; 
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.brightness == Brightness.dark ? Color(0xFF181A20) : Colors.white,
      appBar: AppBar(
        title: Text(widget.coinName, style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: theme.primaryColor,
        elevation: 0,
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (_coinImageUrl != null)
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 12)],
                      ),
                      child: CircleAvatar(
                        backgroundImage: NetworkImage(_coinImageUrl!),
                        radius: 48,
                        backgroundColor: Colors.transparent,
                      ),
                    ),
                  SizedBox(height: 20),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _infoCard('Market Cap', '\$${_marketCap.toStringAsFixed(2)}', Icons.pie_chart, theme),
                      _infoCard('24h Volume', '\$${_volume24h.toStringAsFixed(2)}', Icons.show_chart, theme),
                      _infoCard('24h Change', '${_priceChange24h.toStringAsFixed(2)}%', Icons.trending_up, theme, color: _priceChange24h >= 0 ? Colors.green : Colors.red),
                      _infoCard('7d Change', '${_priceChange7d.toStringAsFixed(2)}%', Icons.trending_up, theme, color: _priceChange7d >= 0 ? Colors.green : Colors.red),
                      _infoCard('30d Change', '${_priceChange30d.toStringAsFixed(2)}%', Icons.trending_up, theme, color: _priceChange30d >= 0 ? Colors.green : Colors.red),
                      _infoCard('1y Change', '${_priceChange1y.toStringAsFixed(2)}%', Icons.trending_up, theme, color: _priceChange1y >= 0 ? Colors.green : Colors.red),
                      _infoCard('Circulating', _circulatingSupply.toStringAsFixed(0), Icons.sync, theme),
                      _infoCard('Total Supply', _totalSupply?.toStringAsFixed(0) ?? 'N/A', Icons.all_inclusive, theme),
                      _infoCard('Max Supply', _maxSupply?.toStringAsFixed(0) ?? 'N/A', Icons.maximize, theme),
                    ],
                  ),
                  SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Price Chart (Last 7 Days)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),
                        _spots.isNotEmpty
                            ? AspectRatio(
                                aspectRatio: 1.70,
                                child: LineChart(
                                  LineChartData(
                                    lineBarsData: [
                                      LineChartBarData(
                                        spots: _spots,
                                        isCurved: true,
                                        gradient: LinearGradient(colors: [Colors.indigo, Colors.blue]),
                                        barWidth: 3,
                                        belowBarData: BarAreaData(show: true, gradient: LinearGradient(colors: [Colors.blue.withOpacity(0.3), Colors.transparent])),
                                        dotData: FlDotData(show: false),
                                      ),
                                    ],
                                    titlesData: FlTitlesData(
                                      leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40)),
                                      bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                      topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                      rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                    ),
                                    borderData: FlBorderData(show: true, border: Border.all(color: const Color(0xff37434d), width: 1)),
                                    gridData: FlGridData(show: true),
                                  ),
                                ),
                              )
                            : Text('Price chart data is not available.'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _infoCard(String title, String value, IconData icon, ThemeData theme, {Color? color}) {
    return Container(
      width: 140,
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color ?? theme.primaryColor, size: 28),
          SizedBox(height: 8),
          Text(title, style: TextStyle(fontSize: 14, color: theme.hintColor)),
          SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color ?? theme.textTheme.bodyLarge?.color)),
        ],
      ),
    );
  }
}
