import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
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
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  final Map<String, Map<String, dynamic>> _kategoriData = {
    'Shalat Wajib': {
      'icon': Icons.mosque_outlined,
      'color': const Color(0xFF2F9E44), // Forest green
      'gradient': const [Color(0xFF51CF66), Color(0xFF2F9E44)],
      'examples': const ['Subuh', 'Dzuhur', 'Ashar', 'Maghrib', 'Isya'],
    },
    'Shalat Sunnah': {
      'icon': Icons.nightlight_round,
      'color': const Color(0xFF7950F2), // Deep purple
      'gradient': const [Color(0xFF9775FA), Color(0xFF7950F2)],
      'examples': const ['Tahajud', 'Dhuha', 'Rawatib', 'Witir', 'Tasbih'],
    },
    'Dzikir': {
      'icon': Icons.auto_stories_outlined,
      'color': const Color(0xFFFF922B), // Warm orange
      'gradient': const [Color(0xFFFFC078), Color(0xFFFF922B)],
      'examples': const [
        'Tasbih 33x',
        'Tahmid 33x',
        'Takbir 33x',
        'Istighfar',
        'Shalawat'
      ],
    },
    'Al-Quran': {
      'icon': Icons.menu_book_outlined,
      'color': const Color(0xFF1C7ED6), // Ocean blue
      'gradient': const [Color(0xFF4DABF7), Color(0xFF1C7ED6)],
      'examples': const [
        '1 Juz',
        '1 Halaman',
        'Surah Al-Kahfi',
        'Yasin',
        'Al-Mulk'
      ],
    },
    'Sedekah': {
      'icon': Icons.volunteer_activism_outlined,
      'color': const Color(0xFFE64980), // Rose pink
      'gradient': const [Color(0xFFF783AC), Color(0xFFE64980)],
      'examples': const ['Uang', 'Makanan', 'Pakaian', 'Ilmu', 'Senyuman'],
    },
    'Puasa': {
      'icon': Icons.free_breakfast_outlined,
      'color': const Color(0xFF0CA678), // Teal green
      'gradient': const [Color(0xFF20C997), Color(0xFF0CA678)],
      'examples': const [
        'Senin-Kamis',
        'Ayyamul Bidh',
        'Daud',
        'Arafah',
        'Asyura'
      ],
    },
    'Silaturahmi': {
      'icon': Icons.people_outline,
      'color': const Color(0xFF51CF66), // Fresh green
      'gradient': const [Color(0xFF8CE99A), Color(0xFF51CF66)],
      'examples': const [
        'Kunjungi Keluarga',
        'Telepon Ortu',
        'Chat Teman',
        'Takziah',
        'Jenguk Sakit'
      ],
    },
    'Lainnya': {
      'icon': Icons.add_circle_outline,
      'color': const Color(0xFF495057), // Dark gray
      'gradient': const [Color(0xFF868E96), Color(0xFF495057)],
      'examples': const [
        'Baca Buku Islam',
        'Kajian',
        'Mengajar',
        'Berbakti',
        'Amal Lain'
      ],
    },
  };

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _namaController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  IconData _getIconForKategori(String kategori) {
    return _kategoriData[kategori]?['icon'] ?? Icons.check_circle_outline;
  }

  Color _getColorForKategori(String kategori) {
    return _kategoriData[kategori]?['color'] ?? const Color(0xFF4CAF50);
  }

  List<Color> _getGradientForKategori(String kategori) {
    return _kategoriData[kategori]?['gradient'] ??
        [const Color(0xFF4CAF50), const Color(0xFF388E3C)];
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF4CAF50),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _showExamplesBottomSheet() {
    final examples = _kategoriData[_selectedKategori]?['examples'] ?? [];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Contoh $_selectedKategori',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _getColorForKategori(_selectedKategori),
                  ),
                ),
              ),
              const Divider(height: 1),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: examples.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    leading: Icon(
                      _getIconForKategori(_selectedKategori),
                      color: _getColorForKategori(_selectedKategori),
                    ),
                    title: Text(examples[index]),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      _namaController.text = examples[index];
                      Navigator.pop(context);
                    },
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  void _saveAmalan() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      final amalan = Amalan(
        nama: _namaController.text,
        kategori: _selectedKategori,
        catatan:
            _catatanController.text.isEmpty ? null : _catatanController.text,
        tanggal: _selectedDate,
      );

      if (!mounted) return;

      await Provider.of<AmalanProvider>(context, listen: false)
          .addAmalan(amalan);

      if (!mounted) return;

      // Pop immediately without showing loading state
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final kategoriColor = _getColorForKategori(_selectedKategori);
    final kategoriGradient = _getGradientForKategori(_selectedKategori);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          // Header
          Container(
            height: 200,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: kategoriGradient,
              ),
            ),
            child: SafeArea(
              child: Stack(
                children: [
                  // Back button
                  Positioned(
                    top: 0,
                    left: 0,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  // Background icons
                  Positioned(
                    right: -30,
                    top: 40,
                    child: Opacity(
                      opacity: 0.2,
                      child: Icon(
                        _getIconForKategori(_selectedKategori),
                        size: 150,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  // Title
                  const Align(
                    alignment: Alignment.bottomLeft,
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text(
                        'Tambah Amalan Baru',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              offset: Offset(0, 1),
                              blurRadius: 3.0,
                              color: Color.fromARGB(100, 0, 0, 0),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Scrollable Content
          Expanded(
            child: SingleChildScrollView(
              key: const ValueKey('add_amalan_scroll'),
              physics: const AlwaysScrollableScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Kategori Selection Cards
                      _buildSectionTitle('Pilih Kategori'),
                      const SizedBox(height: 12),
                      _buildKategoriGrid(),
                      const SizedBox(height: 24),

                      // Nama Amalan
                      _buildSectionTitle('Detail Amalan'),
                      const SizedBox(height: 12),
                      _buildCard(
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _namaController,
                              keyboardType: TextInputType.text,
                              textInputAction: TextInputAction.done,
                              textCapitalization: TextCapitalization.sentences,
                              autocorrect: false,
                              enableSuggestions: true,
                              maxLength: 100,
                              style: TextStyle(
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.color,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: InputDecoration(
                                labelText: 'Nama Amalan',
                                labelStyle: TextStyle(color: kategoriColor),
                                hintText: 'Contoh: Shalat Subuh, Baca Yasin',
                                hintStyle: TextStyle(
                                  color: Colors.grey[400],
                                  fontSize: 14,
                                ),
                                filled: true,
                                fillColor: Theme.of(context).cardColor,
                                counterText: '',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                      color: kategoriColor, width: 2),
                                ),
                                prefixIcon: Icon(
                                  _getIconForKategori(_selectedKategori),
                                  color: kategoriColor,
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    Icons.lightbulb_outline,
                                    color: kategoriColor,
                                  ),
                                  onPressed: _showExamplesBottomSheet,
                                  tooltip: 'Lihat contoh',
                                ),
                              ),
                              onFieldSubmitted: (_) {
                                FocusScope.of(context).unfocus();
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Nama amalan tidak boleh kosong';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _catatanController,
                              keyboardType: TextInputType.multiline,
                              textInputAction: TextInputAction.newline,
                              textCapitalization: TextCapitalization.sentences,
                              autocorrect: true,
                              enableSuggestions: true,
                              maxLines: 3,
                              minLines: 3,
                              maxLength: 500,
                              style: TextStyle(
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.color,
                                fontSize: 16,
                              ),
                              decoration: InputDecoration(
                                labelText: 'Catatan (Opsional)',
                                labelStyle: TextStyle(color: kategoriColor),
                                hintText:
                                    'Tambahkan catatan atau detail tambahan...',
                                hintStyle: TextStyle(
                                  color: Colors.grey[400],
                                  fontSize: 14,
                                ),
                                filled: true,
                                fillColor: Theme.of(context).cardColor,
                                counterText: '',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                      color: kategoriColor, width: 2),
                                ),
                                prefixIcon: Padding(
                                  padding: const EdgeInsets.only(bottom: 50),
                                  child: Icon(
                                    Icons.note_outlined,
                                    color: kategoriColor,
                                  ),
                                ),
                                alignLabelWithHint: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Tanggal
                      _buildSectionTitle('Tanggal Amalan'),
                      const SizedBox(height: 12),
                      _buildCard(
                        child: ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: kategoriColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.calendar_today,
                              color: kategoriColor,
                            ),
                          ),
                          title: const Text(
                            'Tanggal',
                            style: TextStyle(
                              color: Color(0xFF666666),
                              fontSize: 14,
                            ),
                          ),
                          subtitle: Text(
                            DateFormat('EEEE, dd MMMM yyyy')
                                .format(_selectedDate),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF333333),
                            ),
                          ),
                          trailing: Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: kategoriColor,
                          ),
                          onTap: () => _selectDate(context),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Save Button
                      Hero(
                        tag: 'save_button',
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _saveAmalan,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kategoriColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 4,
                            shadowColor: kategoriColor.withOpacity(0.5),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white),
                                  ),
                                )
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.check_circle_outline),
                                    SizedBox(width: 8),
                                    Text(
                                      'SIMPAN AMALAN',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: kategoriColor,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: BorderSide(color: kategoriColor, width: 2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'BATAL',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: child,
    );
  }

  Widget _buildKategoriGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: _kategoriData.length,
      itemBuilder: (context, index) {
        final kategori = _kategoriData.keys.elementAt(index);
        final isSelected = _selectedKategori == kategori;
        final color = _getColorForKategori(kategori);

        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedKategori = kategori;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isSelected ? color : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? color : Colors.grey[300]!,
                width: isSelected ? 2 : 1,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: color.withOpacity(0.3),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        spreadRadius: 1,
                      ),
                    ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _getIconForKategori(kategori),
                  size: 32,
                  color: isSelected ? Colors.white : color,
                ),
                const SizedBox(height: 6),
                Text(
                  kategori,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? Colors.white : const Color(0xFF333333),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
