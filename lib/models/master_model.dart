class Master {
  final int id;
  final String nopel;
  final String nama;
  final String alamat;
    final bool statusBacaan;
  final String? statusPelanggan;
 final double lalu;
  final String rayon;
  final String? kelurahan;
 
  final double? lati;
  final double? longi;
  final double? alti;
  final String? time;
  final String periode;
  Master({
    required this.id,
    required this.nopel,
    required this.nama,
    required this.alamat,
    required this.statusBacaan,
    required this.statusPelanggan,
    required this.lalu,
    required this.rayon,
    required this.periode,
    this.kelurahan,
   
    this.lati,
    this.longi,
    this.alti,
    this.time,
  });

  factory Master.fromMap(Map<String, dynamic> map) {
    return Master(
      id: map['_id'],
      nopel: map['nopel']?? '',
      nama: map['nama']?? '',
      alamat: map['alamat']?? '',
      statusBacaan: map['statusBacaan'] == 1 || map['statusBacaan'] == true,
      statusPelanggan:map['statusPelanggan']?? '',
    lalu: double.tryParse(map['lalu'].toString()) ?? 0.0,
      rayon: map['rayon']?? '',
      kelurahan: map['kelurahan']?? '',
      
      lati: double.tryParse(map['lati'].toString()) ?? 0.0,
      longi: double.tryParse(map['longi'].toString()) ?? 0.0,
      alti: double.tryParse(map['alti'].toString()) ?? 0.0,
      time: map['time']?.toString(),
      periode:map['periode']?? ''
    );
  }

  Map<String, dynamic> toMap() {
    return {
      '_id': id,
      'nopel': nopel,
      'nama': nama,
      'alamat': alamat,
      'statusBacaan': statusBacaan,
      'statusPelanggan':statusPelanggan,
      'lalu': lalu,
      'rayon': rayon,
      'kelurahan': kelurahan,
      
      'lati': lati,
      'longi': longi,
      'alti': alti,
      'time': time,
      'periode':periode,
    };
  }
   /// Penting supaya DropdownSearch bisa tampil "NOPel - Nama"
  @override
  String toString() => "$nopel - $nama";

  /// Penting untuk track item unik di dropdown
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Master &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

}

