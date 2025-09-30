import 'package:crypto_app/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:crypto_app/providers/crypto_provider.dart';
import 'package:crypto_app/pages/coin_detail_page.dart';
import 'package:crypto_app/pages/favorites_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(
        () => Provider.of<CryptoProvider>(context, listen: false).fetchCoins());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.brightness == Brightness.dark ? Color(0xFF181A20) : Colors.white,
      appBar: AppBar(
        title: Text('Kripto Para Takip', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: theme.primaryColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              theme.brightness == Brightness.dark ? Icons.light_mode : Icons.dark_mode,
              color: Colors.white,
            ),
            onPressed: () {
              Provider.of<ThemeProvider>(context, listen: false).toggleTheme(theme.brightness == Brightness.light);
            },
          ),
          IconButton(
            icon: Icon(Icons.favorite, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const FavoritesPage()),
              );
            }
          ),
        ],
      ),
      body: Consumer<CryptoProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: 'Ara',
                    prefixIcon: Icon(Icons.search),
                    filled: true,
                    fillColor: theme.cardColor,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onChanged: (value) {
                    provider.updateSearchQuery(value);
                  },
                ),
              ),
              Expanded(
                child: provider.coins.isEmpty
                    ? Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        itemCount: provider.coins.length,
                        itemBuilder: (context, index) {
                          final coin = provider.coins[index];
                          final isFav = provider.isFavorite(coin['id']);
                          return Container(
                            margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                            decoration: BoxDecoration(
                              color: theme.cardColor,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
                            ),
                            child: ListTile(
                              contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                              leading: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8)],
                                ),
                                child: CircleAvatar(
                                  backgroundImage: NetworkImage(coin['image']),
                                  radius: 24,
                                  backgroundColor: Colors.transparent,
                                ),
                              ),
                              title: Text(coin['name'], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              subtitle: Text('Fiyat: \$${coin['current_price']}', style: TextStyle(fontSize: 14, color: theme.hintColor)),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: Icon(
                                      isFav ? Icons.star : Icons.star_border,
                                      color: isFav ? Colors.amber : Colors.grey,
                                      size: 20,
                                    ),
                                    onPressed: () {
                                      provider.toggleFavorite(coin['id']);
                                    },
                                    padding: EdgeInsets.zero,
                                    constraints: BoxConstraints(),
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    coin['symbol'].toUpperCase(),
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                  ),
                                ],
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CoinDetailPage(
                                        coinId: coin['id'],
                                        coinName: coin['name'],
                                      ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// Grafiksel fiyat geçmişi için detay sayfası:
