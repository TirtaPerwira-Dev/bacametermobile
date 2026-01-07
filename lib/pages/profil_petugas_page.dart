import 'package:flutter/material.dart';
import 'package:baca_meter_online/helpers/app_preference.dart';

class ProfilPetugasPage extends StatefulWidget {
  const ProfilPetugasPage({super.key});

  @override
  State<ProfilPetugasPage> createState() => _ProfilPetugasPageState();
}

class _ProfilPetugasPageState extends State<ProfilPetugasPage> {
  final TextEditingController namaPetugas = TextEditingController();
  final TextEditingController urlServer = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    namaPetugas.text = await AppPreferences.getNamaUser() ?? '';
    urlServer.text = await AppPreferences.getServerUrl() ?? '';
    setState(() {});
  }

  Future<void> _saveData() async {
    await AppPreferences.setNamaUser(namaPetugas.text);
    await AppPreferences.setServerUrl(urlServer.text);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Data berhasil disimpan!")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Petugas')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: namaPetugas,
              decoration: const InputDecoration(
                labelText: 'Nama Petugas',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: urlServer,
              decoration: const InputDecoration(
                labelText: 'Alamat server',
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _saveData,
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
