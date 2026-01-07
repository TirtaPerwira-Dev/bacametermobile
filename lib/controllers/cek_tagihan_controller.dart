
import 'package:get/get.dart';

import '../models/cek_tagihan_response.dart';
import '../services/cek_tagihan_services.dart';
import 'auth_services.dart';

class CekTagihanController extends GetxController {
  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final data = Rxn<CekTagihanResponse>();

  Future<void> cekTagihan(String nolangg) async {
    if (nolangg.length != 8) {
      errorMessage.value = 'Nomor langganan harus 8 digit';
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';
      data.value = null;

      final result =
          await CekTagihanService.cekTagihan(nolangg);

      data.value = result;
    } catch (e) {
      if (e.toString().contains('TOKEN_EXPIRED')) {
        AuthService.clearToken();
        errorMessage.value = 'Sesi habis, silakan ulangi';
      } else {
        errorMessage.value = 'Gagal mengambil data tagihan';
      }
    } finally {
      isLoading.value = false;
    }
  }
}
