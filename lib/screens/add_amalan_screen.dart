import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/amalan.dart';
import '../providers/amalan_provider.dart';

class AddAmalanScreen extends StatefulWidget {
  const AddAmalanScreen({Key? key}) : super(key: key);

  @override
  State<AddAmalanScreen> createState() => _AddAmalanScreenState();
}

class _AddAmalanScreenState extends State<AddAmalanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _catatanController = TextEditingController();
  String _selectedKategori = 'Shalat Wajib';

  final List<String> _kategoriList = [
    'Shalat Wajib',
    'Shalat Sunnah',
    'Dzikir',
    'Al-Quran',
    'Sedekah',
    'Lainnya',
  ];

  @override
  void dispose() {
    _namaController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Amalan'),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).primaryColor.withOpacity(0.1),
              Theme.of(context).scaffoldBackgroundColor,
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _namaController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Amalan',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Nama amalan tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedKategori,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    border: OutlineInputBorder(),
                  ),
                  items: _kategoriList.map((String kategori) {
                    return DropdownMenuItem(
                      value: kategori,
                      child: Text(kategori),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _selectedKategori = newValue;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _catatanController,
                  decoration: const InputDecoration(
                    labelText: 'Catatan (opsional)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      final amalan = Amalan(
                        nama: _namaController.text,
                        kategori: _selectedKategori,
                        catatan: _catatanController.text.isEmpty
                            ? null
                            : _catatanController.text,
                        tanggal: DateTime.now(),
                      );

                      Provider.of<AmalanProvider>(context, listen: false)
                          .addAmalan(amalan);

                      Navigator.pop(context);
                    }
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.0),
                    child: Text('Simpan Amalan'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}