class DataTagihan {
  final String nolangg;
  final String namaPelanggan;
  final String alamat;
  final String periode;
  final String golongan;

  final double pakai;
  final double total;
  final double denda;
  final double totalPlusDenda;

  final String? tokenBayar;
  final String? periodeNa;

  DataTagihan({
    required this.nolangg,
    required this.namaPelanggan,
    required this.alamat,
    required this.periode,
    required this.golongan,
    required this.pakai,
    required this.total,
    required this.denda,
    required this.totalPlusDenda,
    this.tokenBayar,
    this.periodeNa,
  });

  factory DataTagihan.fromJson(Map<String, dynamic> json) {
    return DataTagihan(
      nolangg: json['Nolangg'] ?? '',
      namaPelanggan: json['NamaPelanggan'] ?? '',
      alamat: json['Alamat'] ?? '',
      periode: json['Periode'].toString(),
      golongan: json['Golongan'] ?? '',
      pakai: (json['Pakai'] ?? 0).toDouble(),
      total: (json['Total'] ?? 0).toDouble(),
      denda: (json['Denda'] ?? 0).toDouble(),
      totalPlusDenda: (json['TotalPlusDenda'] ?? 0).toDouble(),
      tokenBayar: json['TokenBayar'],
      periodeNa: json['PeriodeNa'],
    );
  }
}
