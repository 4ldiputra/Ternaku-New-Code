import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ternaku_app/screens/sell_list.dart';
import '../providers/app_state.dart';
import '../config/app_colors.dart';
import '../widgets/product_card.dart';
import '../utils/dialog.dart';

class MarketplaceHeader extends StatelessWidget {
  final VoidCallback onToggleBookmarkView;
  final bool isViewingBookmarks;
  final AppState appState;
  final bool isLoggedIn;

  const MarketplaceHeader({
    super.key,
    required this.onToggleBookmarkView,
    required this.isViewingBookmarks,
    required this.appState,
    required this.isLoggedIn,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Marketplace',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        Row(
          children: [
            TextButton(
              onPressed: () {
                if (isLoggedIn) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PenjualanAktifScreen(),
                    ),
                  );
                } else {
                  showLoginRequiredDialog(context);
                }
              },
              child: const Text(
                'Jual',
                style: TextStyle(color: Colors.black54),
              ),
            ),
            TextButton(
              onPressed: () {},
              child: const Text(
                'Beranda',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(
              onPressed: () {},
              child: const Text(
                'Kategori',
                style: TextStyle(color: Colors.black54),
              ),
            ),
          ],
        ),
      ],
    );
  }
}


class MarketplacePage extends StatefulWidget {
  final bool isLoggedIn;

  const MarketplacePage({super.key, required this.isLoggedIn});

  @override
  State<MarketplacePage> createState() => _MarketplacePageState();
}

class _MarketplacePageState extends State<MarketplacePage> {
  bool _isViewingBookmarks = false;

  void _toggleBookmarkView() {
    setState(() {
      _isViewingBookmarks = !_isViewingBookmarks;
    });
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 64, color: Colors.grey),
        const SizedBox(height: 16),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40.0),
          child: Text(subtitle, textAlign: TextAlign.center),
        ),
      ],
    );
  }

  Widget _buildFilterAndBookmarkControls(AppState appState) {
    final bookmarkCount = appState.bookmarks.length;
    final bool hasBookmarks = bookmarkCount > 0;

    return Row(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              onPressed: _toggleBookmarkView,
              icon: Icon(
                _isViewingBookmarks ? Icons.bookmark : Icons.bookmark_border,
                color: _isViewingBookmarks ? Colors.blue : Colors.black87,
                size: 28,
              ),
            ),
            if (hasBookmarks && !_isViewingBookmarks)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 14,
                    minHeight: 14,
                  ),
                  child: Text(
                    '$bookmarkCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 8),
        ElevatedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.filter_list, size: 16),
          label: const Text('Filter'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[400],
            foregroundColor: Colors.black87,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        final displayList =
            _isViewingBookmarks ? appState.bookmarks : appState.products;

        if (displayList.isEmpty) {
          final String title = _isViewingBookmarks
              ? 'Daftar Bookmark Kosong'
              : 'Marketplace Kosong';
          final String subtitle = _isViewingBookmarks
              ? 'Tambahkan produk yang Anda sukai ke daftar ini.'
              : 'Belum ada produk ternak yang tersedia untuk dijual.';

          return Scaffold(
            appBar: PreferredSize(
              preferredSize: const Size.fromHeight(135.0),
              child: SafeArea(
                child: Column(
                  children: [
                    Container(
                      color: AppColors.primary,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 8.0),
                      child: MarketplaceHeader(
                        appState: appState,
                        onToggleBookmarkView: _toggleBookmarkView,
                        isViewingBookmarks: _isViewingBookmarks,
                        isLoggedIn: appState.isLoggedIn, 
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _isViewingBookmarks
                                ? 'Produk Favorit Anda'
                                : 'Untuk Anda',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          _buildFilterAndBookmarkControls(appState),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            body: Center(
              child: _buildEmptyState(
                icon: _isViewingBookmarks
                    ? Icons.bookmark_border_outlined
                    : Icons.store_mall_directory_outlined,
                title: title,
                subtitle: subtitle,
              ),
            ),
          );
        }

        return Scaffold(
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(130.0),
            child: SafeArea(
              child: Column(
                children: [
                  Container(
                    color: AppColors.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 8.0,
                    ),
                    child: MarketplaceHeader(
                      appState: appState,
                      onToggleBookmarkView: _toggleBookmarkView,
                      isViewingBookmarks: _isViewingBookmarks,
                      isLoggedIn: appState.isLoggedIn, 

                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _isViewingBookmarks
                              ? 'Produk Favorit Anda'
                              : 'Untuk Anda',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        _buildFilterAndBookmarkControls(appState),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          body: RefreshIndicator(
            onRefresh: appState.loadMarketplaceData,
            color: Colors.blue,
            child: GridView.builder(
              padding: const EdgeInsets.all(12.0),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12.0,
                mainAxisSpacing: 12.0,
                childAspectRatio: 0.8,
              ),
              itemCount: displayList.length + 1,
              itemBuilder: (context, index) {
                if (index == displayList.length) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Text(
                        "Sudah menampilkan semua produk",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                final product = displayList[index];
                return ProductCard(product: product);
              },
            ),
          ),
        );
      },
    );
  }
}
