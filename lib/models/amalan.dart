class Amalan {
  final int? id;
  final String nama;
  bool isCompleted;
  String? catatan;
  final String kategori;
  final DateTime tanggal;

  Amalan({
    this.id,
    required this.nama,
    this.isCompleted = false,
    this.catatan,
    required this.kategori,
    required this.tanggal,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'isCompleted': isCompleted ? 1 : 0,
      'catatan': catatan,
      'kategori': kategori,
      'tanggal': tanggal.toIso8601String(),
    };
  }

  factory Amalan.fromMap(Map<String, dynamic> map) {
    return Amalan(
      id: map['id'],
      nama: map['nama'],
      isCompleted: map['isCompleted'] == 1,
      catatan: map['catatan'],
      kategori: map['kategori'],
      tanggal: DateTime.parse(map['tanggal']),
    );
  }
}
