//Importation de âckages nécessaires
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_grid/responsive_grid.dart';

//Point d'entrée de l'application Flutter
void main() {
  runApp(const ProviderScope(child: CryptoMonnaieApp()));
}

class CryptoMonnaieApp extends StatelessWidget {
  const CryptoMonnaieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Crypto monnaie App CoinGecko',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: CryptoHomePage(),
    );
  }
}

//  Provider pour l’API CoinGecko
final cryptoProvider = FutureProvider<List<dynamic>>((ref) async {
  const apiUrl =
      "https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=12&page=1&sparkline=false";
  final response = await http.get(Uri.parse(apiUrl));

  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  } else {
    throw Exception("Erreur de chargement des cryptos");
  }
});

// Page d’accueil
class CryptoHomePage extends ConsumerWidget {
  const CryptoHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cryptoData = ref.watch(cryptoProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Marché Crypto (CoinGecko)'),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.refresh(cryptoProvider.future),
        child: cryptoData.when(
          data: (cryptos) => SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: ResponsiveGridList(
              desiredItemWidth: 160,
              minSpacing: 12,
              children: cryptos.map((crypto) {
                final change = crypto['price_change_percentage_24h'] ?? 0.0;
                final color = change > 0 ? Colors.green : Colors.red;
                return Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.network(crypto['image'], width: 50, height: 50),
                        const SizedBox(height: 8),
                        Text(
                          crypto['name'],
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        Text(
                          crypto['symbol'].toString().toUpperCase(),
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "\$${crypto['current_price']}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "${change.toStringAsFixed(2)}%",
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text('Erreur : $error')),
        ),
      ),
    );
  }
}
