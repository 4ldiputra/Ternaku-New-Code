import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../widgets/product_card.dart';
// Import model yang benar, asumsikan ProductCard sudah menerima MarketplaceModel
import '../models/marketplace_model.dart'; 

class BookmarkPage extends StatelessWidget {
  const BookmarkPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookmark'),
        backgroundColor: Colors.white,
      ),
      body: Consumer<AppState>(
        builder: (context, appState, child) {
          if (!appState.isLoggedIn) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Login untuk melihat bookmark Anda.'),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      // Ganti dengan route login Anda yang sebenarnya
                      Navigator.pushNamed(context, '/login'); 
                    },
                    child: const Text('Login'),
                  ),
                ],
              ),
            );
          }

          // ASUMSI: appState.bookmarks sekarang adalah List<MarketplaceModel>
          final List<MarketplaceModel> bookmarkedProducts = appState.bookmarks.cast<MarketplaceModel>();


          if (bookmarkedProducts.isEmpty) {
            return const Center(child: Text('Anda belum memiliki bookmark.'));
          }

          return GridView.builder(
            padding: const EdgeInsets.all(12.0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12.0,
              mainAxisSpacing: 12.0,
              childAspectRatio: 0.8,
            ),
            itemCount: bookmarkedProducts.length,
            itemBuilder: (context, index) {
              final product = bookmarkedProducts[index];

              // ProductCard sekarang mengharapkan MarketplaceModel,
              // dan product yang kita ambil dari bookmarkedProducts juga MarketplaceModel.
              return ProductCard(product: product);
            },
          );
        },
      ),
    );
  }
}