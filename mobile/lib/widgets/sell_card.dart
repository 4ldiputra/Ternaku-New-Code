import 'package:flutter/material.dart';
import '../models/penjualan_model.dart';
import '../config/app_colors.dart';

class PenjualanCard extends StatelessWidget {
  final PenjualanModel sale;
  final Function(PenjualanModel) onDelete;
  final Function(PenjualanModel) onEdit;

  const PenjualanCard({
    super.key,
    required this.sale,
    required this.onDelete,
    required this.onEdit,
  });

  String _formatCurrency(int amount) {
    return 'Rp ${amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    )}';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      elevation: 3,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 120,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.grey.withOpacity(0.1),
              image: sale.imageUrl != null
                  ? DecorationImage(
                      image: NetworkImage(sale.imageUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: sale.imageUrl == null
                ? const Center(
                    child: Icon(Icons.photo_size_select_actual_outlined, size: 40, color: AppColors.grey),
                  )
                : null,
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        sale.jenis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: AppColors.black,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(
                      height: 24,
                      child: PopupMenuButton<String>(
                        padding: EdgeInsets.zero,
                        onSelected: (String result) {
                          if (result == 'edit') {
                            onEdit(sale);
                          } else if (result == 'delete') {
                            onDelete(sale);
                          }
                        },
                        itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                          const PopupMenuItem<String>(
                            value: 'edit',
                            child: ListTile(
                              leading: Icon(Icons.edit, color: Colors.blue),
                              title: Text('Edit Penawaran'),
                            ),
                          ),
                          const PopupMenuItem<String>(
                            value: 'delete',
                            child: ListTile(
                              leading: Icon(Icons.delete_forever, color: Colors.red),
                              title: Text('Hapus Penawaran'),
                            ),
                          ),
                        ],
                        icon: const Icon(Icons.more_vert, color: AppColors.black, size: 20),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _formatCurrency(sale.hargaJual),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Umur: ${sale.umur} bulan | Berat: ${sale.berat} kg',
                  style: const TextStyle(fontSize: 11, color: AppColors.grey),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}