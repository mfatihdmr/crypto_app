import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/crypto_provider.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorilerim'),
      ),
      body: Consumer<CryptoProvider>(
        builder: (context, cryptoProvider, child) {
          final favoriteCoins = cryptoProvider.favoriteCoins;

          if (favoriteCoins.isEmpty) {
            return const Center(
              child: Text('Henüz favori coin eklemediniz.'),
            );
          }

          return ListView.builder(
            itemCount: favoriteCoins.length,
            itemBuilder: (context, index) {
              final coin = favoriteCoins[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: NetworkImage(coin['image']),
                ),
                title: Text(coin['name']),
                subtitle: Text(coin['symbol'].toUpperCase()),
                trailing: IconButton(
                  icon: Icon(
                    cryptoProvider.isFavorite(coin['id'])
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: cryptoProvider.isFavorite(coin['id'])
                        ? Colors.red
                        : null,
                  ),
                  onPressed: () {
                    cryptoProvider.toggleFavorite(coin['id']);
                  },
                ),
                onTap: () {
                  // Navigate to coin detail page if needed
                },
              );
            },
          );
        },
      ),
    );
  }
}