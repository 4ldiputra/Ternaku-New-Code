import 'package:flutter/material.dart';
import '../config/app_colors.dart';
import '../models/penjualan_model.dart';

class TawarkanBaruScreen extends StatefulWidget {
  final String userName;
  const TawarkanBaruScreen({super.key, required this.userName});

  @override
  State<TawarkanBaruScreen> createState() => _TawarkanBaruScreenState();
}

class _TawarkanBaruScreenState extends State<TawarkanBaruScreen> {
  final _formKey = GlobalKey<FormState>(); 

  String _judul = ''; 
  int _harga = 0;
  String? _kategori;
  String? _kondisi; 
  String _deskripsi = '';
  
  late String _peternakName;

  final List<String> _kategoriList = ['Sapi', 'Kambing', 'Ayam', 'Domba', 'Bebek'];
  final List<String> _kondisiList = ['Sangat Sehat', 'Sehat', 'Siap Jual', 'Perlu Perawatan'];

  @override
  void initState() {
    super.initState();
    _peternakName = widget.userName; 
  }

  void _terbitkanPenawaran() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
    
      final newOffer = PenjualanModel(
        ternakId: 0,
        jk: 'Jantan',
        peternakName: _peternakName,
        jenis: _kategori ?? 'Lainnya',
        umur: 0,
        berat: 0,
        hargaJual: _harga,
        tglJual: DateTime.now().toIso8601String(),
        imageUrl: null,
      );

      print('Mencoba menerbitkan: ${newOffer.toJson()}');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Penawaran berhasil diterbitkan!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Tawaran baru',
          style: TextStyle(color: AppColors.black, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0.5,
        actions: [
          TextButton(
            onPressed: _terbitkanPenawaran,
            child: const Text(
              'Terbitkan',
              style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _buildPeternakHeader(),
              const SizedBox(height: 20),
              _buildFotoPicker(),
              const SizedBox(height: 30),
              _buildTextField(
                label: 'Judul', 
                hint: 'Contoh: Sapi Qurban Jantan Sehat', 
                onSave: (val) => _judul = val ?? '', 
                isRequired: true,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                label: 'Harga', 
                hint: 'Masukkan harga jual (Rp)', 
                onSave: (val) => _harga = int.tryParse(val ?? '0') ?? 0, 
                keyboardType: TextInputType.number, 
                isRequired: true,
              ),
              const SizedBox(height: 16),
              _buildDropdownField(
                title: 'Kategori',
                hint: 'Pilih jenis ternak',
                items: _kategoriList,
                value: _kategori,
                onChanged: (String? newValue) {
                  setState(() {
                    _kategori = newValue;
                  });
                },
              ),
              const SizedBox(height: 16),
              _buildDropdownField(
                title: 'Kondisi',
                hint: 'Pilih kondisi ternak',
                items: _kondisiList,
                value: _kondisi,
                onChanged: (String? newValue) {
                  setState(() {
                    _kondisi = newValue;
                  });
                },
              ),
              const SizedBox(height: 16),
              _buildTextField(
                label: 'Deskripsi', 
                hint: 'Tambahkan detail ternak Anda', 
                onSave: (val) => _deskripsi = val ?? '', 
                maxLines: 3, 
                isRequired: false,
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPeternakHeader() {
    return Row(
      children: [
        const CircleAvatar(
          backgroundColor: AppColors.grey,
          backgroundImage: NetworkImage('https://via.placeholder.com/150'),
          radius: 20,
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _peternakName, 
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const Text(
              'Penawaran di Marketplace',
              style: TextStyle(color: AppColors.grey, fontSize: 12),
            ),
          ],
        ),
        const Spacer(),
        const Icon(Icons.shopping_bag_outlined, size: 18, color: AppColors.grey), 
      ],
    );
  }

  Widget _buildFotoPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Column(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: IconButton(
                  icon: const Icon(Icons.add_a_photo_outlined, size: 30, color: AppColors.grey),
                  onPressed: () {},
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tambahkan foto',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Foto: 0/10 · Pilih foto utama tawaran Anda terlebih dahulu.',
          style: TextStyle(fontSize: 12, color: AppColors.grey),
        ),
        InkWell(
          onTap: () {},
          child: const Text(
            'Cara mengambil foto tawaran terbaik',
            style: TextStyle(fontSize: 12, color: AppColors.primary),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String label, 
    required String hint, 
    required ValueChanged<String?> onSave, 
    TextInputType keyboardType = TextInputType.text, 
    int maxLines = 1, 
    bool isRequired = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            border: const OutlineInputBorder(borderSide: BorderSide(color: AppColors.grey)),
            focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: AppColors.primary, width: 2)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            floatingLabelBehavior: FloatingLabelBehavior.never, 
          ),
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: (value) {
            if (isRequired && (value == null || value.isEmpty)) {
              return 'Kolom $label harus diisi.';
            }
            if (keyboardType == TextInputType.number && isRequired && int.tryParse(value!) == 0) {
              return 'Harga harus lebih dari 0.';
            }
            return null;
          },
          onSaved: onSave,
        ),
        if (!isRequired) 
          const Padding(
            padding: EdgeInsets.only(top: 4, left: 4),
            child: Text('Opsional', style: TextStyle(color: AppColors.grey, fontSize: 12)),
          ),
      ],
    );
  }
  
  Widget _buildDropdownField({
    required String title,
    required String hint,
    required List<String> items,
    required String? value,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: title,
        hintText: hint,
        border: const OutlineInputBorder(borderSide: BorderSide(color: AppColors.grey)),
        focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: AppColors.primary, width: 2)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        floatingLabelBehavior: FloatingLabelBehavior.never,
      ),
      value: value,
      items: items.map((String item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(item),
        );
      }).toList(),
      onChanged: onChanged,
      validator: (val) {
        if (val == null || val.isEmpty) {
          return 'Pilih $title.';
        }
        return null;
      },
    );
  }
}