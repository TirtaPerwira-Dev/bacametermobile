import 'package:baca_meter_online/models/data_tagihan.dart';

class CekTagihanResponse {
  final String token;
  final List<DataTagihan> dataTagihan;

  CekTagihanResponse({
    required this.token,
    required this.dataTagihan,
  });

  factory CekTagihanResponse.fromJson(Map<String, dynamic> json) {
    return CekTagihanResponse(
      token: json['Token'] ?? '',
      dataTagihan: (json['DataTagihan'] as List? ?? [])
          .map((e) => DataTagihan.fromJson(e))
          .toList(),
    );
  }
}
