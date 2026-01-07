class Bacaan {
  final int id;
  final String tglbaca;
  final String waktu;
  final String nopel;
  final String nama;
  final String alamat;
  final double lalu;
  final double ini;
  final String cater;
  final String rayon;
  final int status;
  final String? ket;
  final double? lati;
  final double? longi;
  final double? alti;
  final String? time;
  final String periode;

   // 🔥 NEW
  final int? isUploaded; // 0 = belum, 1 = sudah
  final String? photopath; // path file foto lokal
  Bacaan({
    required this.id,
    required this.tglbaca,
    required this.waktu,
    required this.nopel,
    required this.nama,
    required this.alamat,
    required this.lalu,
    required this.ini,
    required this.cater,
    required this.rayon,
    required this.status,
    required this.periode,
    this.ket,
    this.lati,
    this.longi,
    this.alti,
    this.time,
       // 🔥 NEW
    this.isUploaded = 0,
    this.photopath,
  });

  factory Bacaan.fromMap(Map<String, dynamic> map) {
    return Bacaan(
      id: map['_id'],
      tglbaca: map['tglbaca'],
      waktu: map['waktu'],
      nopel: map['nopel'],
      nama: map['nama'],
      alamat: map['alamat'],
      lalu: toDoubleSafe(map['lalu']),
      ini: toDoubleSafe(map['ini']),
      cater: map['cater'],
      rayon: map['rayon'],
      status: map['status'] is int ? map['status'] : int.tryParse(map['status'].toString()) ?? 0,
      ket: map['ket'],
      lati: toDoubleSafe(map['lati']),
      longi: toDoubleSafe(map['longi']),
      alti: toDoubleSafe(map['alti']),
      time: map['time']?.toString(),
      periode:map['periode'],
      // 🔥 NEW
      isUploaded: map['isUploaded'] is int
          ? map['isUploaded']
          : int.tryParse(map['isUploaded']?.toString() ?? "0") ?? 0,

      photopath: map['photopath'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      '_id': id,
      'tglbaca': tglbaca,
      'waktu': waktu,
      'nopel': nopel,
      'nama': nama,
      'alamat': alamat,
      'lalu': lalu,
      'ini': ini,
      'cater': cater,
      'rayon': rayon,
      'status': status,
      'ket': ket,
      'lati': lati,
      'longi': longi,
      'alti': alti,
      'time': time,
      'periode':periode,
       // 🔥 NEW
      'isUploaded': isUploaded ?? 0,
      'photopath': photopath,
    };
  }
   Bacaan copyWith({
    int? id,
    String? nopel,
    String? nama,
    String? alamat,
    String? periode,
    double? lalu,
    double? ini,
    String? tglbaca,
    String? waktu,
    String? cater,
    String? rayon,
    int? status,
    String? ket,
    String? photopath,
    int? isUploaded,
  }) {
    return Bacaan(
      id: id ?? this.id,
      nopel: nopel ?? this.nopel,
      nama: nama ?? this.nama,
      alamat: alamat ?? this.alamat,
      periode: periode ?? this.periode,
      lalu: lalu ?? this.lalu,
      ini: ini ?? this.ini,
      tglbaca: tglbaca ?? this.tglbaca,
      waktu: waktu ?? this.waktu,
      cater: cater ?? this.cater,
      rayon: rayon ?? this.rayon,
      status: status ?? this.status,
      ket: ket ?? this.ket,
      photopath: photopath ?? this.photopath,
      isUploaded: isUploaded ?? this.isUploaded,
    );
  }
}
double toDoubleSafe(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}
