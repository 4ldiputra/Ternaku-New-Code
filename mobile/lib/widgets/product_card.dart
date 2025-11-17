import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/penjualan_model.dart';
import '../providers/app_state.dart';
import '../utils/dialog.dart';
import '../screens/detail_product.dart';

class ProductCard extends StatelessWidget {
  final PenjualanModel product;
  const ProductCard({super.key, required this.product});

  String _getProductName() {
    return '${product.jenis} (${product.ternakId.toString().padLeft(4, '0')})';
  }

  int _getProductId() {
    return product.ternakId;
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: Colors.grey[200],
      child: Center(
        child: Icon(
          Icons.broken_image,
          color: Colors.grey[400],
          size: 40,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    print('PCARD DEBUG: ID: ${product.ternakId}, Jenis: ${product.jenis}, Harga: ${product.hargaJual}');
    return Consumer<AppState>(
      builder: (context, appState, child) {
        final bool isLoggedIn = appState.isLoggedIn;
        final bool isBookmarked = appState.isBookmarked(product);

        final formatter = NumberFormat.currency(
          locale: 'id_ID',
          symbol: 'RP ',
          decimalDigits: 0,
        );

        return GestureDetector(
          onTap: () {
            if (isLoggedIn) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetailPage(product: product),
                ),
              );
            } else {
              showLoginRequiredDialog(context);
            }
          },
          child: Card(
            elevation: 2,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      product.imageUrl != null && product.imageUrl!.isNotEmpty
                          ? Image.network(
                              product.imageUrl!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return Container(
                                  color: Colors.grey[200],
                                  child: const Center(child: CircularProgressIndicator()),
                                );
                              },
                              errorBuilder: (context, error, stackTrace) {
                                return _buildPlaceholderImage();
                              },
                            )
                          : _buildPlaceholderImage(),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.black38,
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: Icon(
                              isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                              color: Colors.white,
                            ),
                            onPressed: () {
                              if (isLoggedIn) {
                                appState.toggleBookmark(product);
                              } else {
                                showLoginRequiredDialog(context);
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getProductName(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      if (isLoggedIn)
                        Text(
                          formatter.format(product.hargaJual),
                          style: TextStyle(
                            color: Colors.orange[800],
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      else
                        Builder(
                          builder: (context) {
                            String priceString = product.hargaJual.toString();
                            const int startDigits = 1;
                            const int endDigits = 3;
                            const int totalShownDigits = startDigits + endDigits;
                            String prefix;

                            if (priceString.length > totalShownDigits) {
                              String start = priceString.substring(0, startDigits);
                              String end = priceString.substring(priceString.length - endDigits);
                              int middleLength = priceString.length - totalShownDigits;
                              String mask = 'X' * middleLength;
                              String unformattedPrefix = '$start$mask$end';

                              String addDots(String text) {
                                String reversed = text.split('').reversed.join('');
                                String result = '';
                                for (int i = 0; i < reversed.length; i++) {
                                  if (i > 0 && i % 3 == 0) {
                                    result += '.';
                                  }
                                  result += reversed[i];
                                }
                                return result.split('').reversed.join('');
                              }

                              prefix = addDots(unformattedPrefix);
                            } else {
                              if (priceString.isNotEmpty) {
                                String start = priceString.substring(0, 1);
                                prefix = '$start...';
                              } else {
                                prefix = "X...";
                              }
                            }

                            return Text(
                              'RP $prefix',
                              style: TextStyle(
                                color: Colors.orange[800]?.withOpacity(0.6),
                                fontWeight: FontWeight.bold,
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
