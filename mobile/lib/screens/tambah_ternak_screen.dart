// lib/screens/tambah_ternak_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/app_colors.dart';
import '../services/session_service.dart';
import '../services/ternak_service.dart';
import '../services/peternak_service.dart'; // ✅ Add this
import '../widgets/custom_button.dart';
import '../widgets/custom_textfield.dart';

class TambahTernakScreen extends StatefulWidget {
  const TambahTernakScreen({Key? key}) : super(key: key);

  @override
  State<TambahTernakScreen> createState() => _TambahTernakScreenState();
}

class _TambahTernakScreenState extends State<TambahTernakScreen> {
  final _formKey = GlobalKey<FormState>();
  final _kodeController = TextEditingController();
  final _kodeTernakController = TextEditingController();
  final _rfidController = TextEditingController();
  final _rasController = TextEditingController();
  final _tglLahirController = TextEditingController();
  final _indukan1Controller = TextEditingController();
  final _indukan2Controller = TextEditingController();

  bool _isLoading = false;
  int _userId = 0;
  int _kelompokId = 0;
  String _userRole = '';

  // ✅ For kelompok role: select peternak
  List<dynamic> _peternakList = [];
  int? _selectedPeternakId;

  String _selectedJenis = 'SAPI';
  String _selectedJK = 'JANTAN';

  final List<String> _jenisOptions = ['SAPI', 'KAMBING', 'DOMBA', 'KERBAU'];
  final List<String> _jkOptions = ['JANTAN', 'BETINA'];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    _userId = await SessionService.getUserId();
    _kelompokId = await SessionService.getKelompokId();
    _userRole = await SessionService.getUserType() ?? 'peternak';

    print('🔍 Tambah Ternak - UserID: $_userId');
    print('🔍 Tambah Ternak - Role: $_userRole');
    print('🔍 Tambah Ternak - KelompokID: $_kelompokId');

    // ✅ Load kode
    await _loadKode();

    // ✅ If kelompok role, load peternak list
    if (_userRole == 'kelompok' && _kelompokId > 0) {
      await _loadPeternakList();
    }
  }

  // ✅ Auto-load kode from session
  Future<void> _loadKode() async {
    final kode = await SessionService.getKode();
    setState(() {
      _kodeController.text = kode;
    });
    print('🔍 Tambah Ternak - Kode: $kode');
  }

  // ✅ Load list peternak for kelompok
  Future<void> _loadPeternakList() async {
    try {
      final result = await PeternakService.getListPeternak(_kelompokId);

      if (result['success'] && result['data'] != null) {
        setState(() {
          _peternakList = result['data'];
        });
        print('✅ Loaded ${_peternakList.length} peternak');
      }
    } catch (e) {
      print('❌ Error loading peternak list: $e');
    }
  }

  @override
  void dispose() {
    _kodeController.dispose();
    _kodeTernakController.dispose();
    _rfidController.dispose();
    _rasController.dispose();
    _tglLahirController.dispose();
    _indukan1Controller.dispose();
    _indukan2Controller.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _tglLahirController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // ✅ Validate peternak selection for kelompok
    if (_userRole == 'kelompok' && _selectedPeternakId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Pilih peternak terlebih dahulu'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // ✅ Use peternakid if kelompok, userid if peternak
      final userIdToSend = _userRole == 'kelompok' ? _selectedPeternakId! : _userId;

      print('📤 Sending addTernak with userId: $userIdToSend (role: $_userRole)');

      final result = await TernakService.addTernak(
        userId: userIdToSend, // ✅ Backend uses this as peternakid
        kode: _kodeController.text.trim(),
        kodeTernak: _kodeTernakController.text.trim(),
        rfid: _rfidController.text.trim(),
        jenis: _selectedJenis,
        jk: _selectedJK,
        ras: _rasController.text.trim(),
        tglLahir: _tglLahirController.text.trim(),
        indukan1: _indukan1Controller.text.trim().isEmpty
            ? null
            : _indukan1Controller.text.trim(),
        indukan2: _indukan2Controller.text.trim().isEmpty
            ? null
            : _indukan2Controller.text.trim(),
      );

      if (!mounted) return;

      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Ternak berhasil ditambahkan!'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );

        // Kembali ke dashboard dengan return true untuk refresh
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Gagal menambah ternak'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: const Text(
          'Tambah Hewan Ternak',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Info
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.primary.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.pets,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Lengkapi data hewan ternak dengan benar',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ✅ Peternak Selection (Only for Kelompok Role)
                if (_userRole == 'kelompok') ...[
                  const Text(
                    'Pilih Peternak',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _selectedPeternakId == null
                            ? AppColors.error.withOpacity(0.3)
                            : AppColors.grey.withOpacity(0.3),
                      ),
                    ),
                    child: DropdownButtonFormField<int>(
                      value: _selectedPeternakId,
                      decoration: InputDecoration(
                        prefixIcon: Icon(
                          Icons.person,
                          color: _selectedPeternakId == null
                              ? AppColors.error
                              : AppColors.primary,
                        ),
                        hintText: 'Pilih Peternak *',
                        hintStyle: TextStyle(
                          color: _selectedPeternakId == null
                              ? AppColors.error
                              : AppColors.grey,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      items: _peternakList.map((peternak) {
                        final peternakId = peternak['peternakid'] as int;
                        final peternakName =
                            peternak['peternak_name']?.toString() ?? 'N/A';
                        return DropdownMenuItem<int>(
                          value: peternakId,
                          child: Text(peternakName),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedPeternakId = value;
                        });
                        print('✅ Selected Peternak ID: $value');
                      },
                      validator: (value) {
                        if (_userRole == 'kelompok' && value == null) {
                          return 'Pilih peternak terlebih dahulu';
                        }
                        return null;
                      },
                    ),
                  ),

                  const SizedBox(height: 24),
                ],

                // Identitas Ternak
                const Text(
                  'Identitas Ternak',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                // Kode Field (Readonly - Auto from Session)
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.grey.withOpacity(0.3),
                    ),
                  ),
                  child: TextFormField(
                    controller: _kodeController,
                    enabled: false,
                    style: const TextStyle(
                      color: AppColors.black,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Kode (Auto)',
                      hintStyle: TextStyle(color: AppColors.grey),
                      prefixIcon: const Icon(Icons.tag, color: AppColors.grey),
                      border: InputBorder.none,
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Kode tidak boleh kosong';
                      }
                      return null;
                    },
                  ),
                ),

                const SizedBox(height: 16),

                CustomTextField(
                  controller: _kodeTernakController,
                  hintText: 'Kode Ternak (contoh: 0011)',
                  prefixIcon: Icons.numbers,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Kode ternak tidak boleh kosong';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                CustomTextField(
                  controller: _rfidController,
                  hintText: 'RFID (contoh: CAD4546)',
                  prefixIcon: Icons.nfc,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'RFID tidak boleh kosong';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 24),

                // Data Ternak
                const Text(
                  'Data Ternak',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                // Jenis Dropdown
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.grey.withOpacity(0.3),
                    ),
                  ),
                  child: DropdownButtonFormField<String>(
                    value: _selectedJenis,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.pets, color: AppColors.primary),
                      hintText: 'Jenis Ternak',
                      border: InputBorder.none,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    items: _jenisOptions.map((jenis) {
                      return DropdownMenuItem(
                        value: jenis,
                        child: Text(jenis),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedJenis = value!;
                      });
                    },
                  ),
                ),

                const SizedBox(height: 16),

                // Jenis Kelamin Dropdown
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.grey.withOpacity(0.3),
                    ),
                  ),
                  child: DropdownButtonFormField<String>(
                    value: _selectedJK,
                    decoration: const InputDecoration(
                      prefixIcon:
                          Icon(Icons.transgender, color: AppColors.primary),
                      hintText: 'Jenis Kelamin',
                      border: InputBorder.none,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    items: _jkOptions.map((jk) {
                      return DropdownMenuItem(
                        value: jk,
                        child: Text(jk),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedJK = value!;
                      });
                    },
                  ),
                ),

                const SizedBox(height: 16),

                CustomTextField(
                  controller: _rasController,
                  hintText: 'Ras (contoh: Etawa)',
                  prefixIcon: Icons.category,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Ras tidak boleh kosong';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Tanggal Lahir
                InkWell(
                  onTap: _selectDate,
                  child: IgnorePointer(
                    child: CustomTextField(
                      controller: _tglLahirController,
                      hintText: 'Tanggal Lahir (YYYY-MM-DD)',
                      prefixIcon: Icons.calendar_today,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Tanggal lahir tidak boleh kosong';
                        }
                        return null;
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Indukan (Optional)
                const Text(
                  'Data Indukan (Opsional)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  controller: _indukan1Controller,
                  hintText: 'Indukan 1 (contoh: CHJ26-0002)',
                  prefixIcon: Icons.family_restroom,
                ),

                const SizedBox(height: 16),

                CustomTextField(
                  controller: _indukan2Controller,
                  hintText: 'Indukan 2 (contoh: CHJ25-0100)',
                  prefixIcon: Icons.family_restroom,
                ),

                const SizedBox(height: 32),

                // Submit Button
                CustomButton(
                  text: 'Tambah Ternak',
                  onPressed: _handleSubmit,
                  isLoading: _isLoading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}