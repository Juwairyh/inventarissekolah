import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_mlkit_entity_extraction/google_mlkit_entity_extraction.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import '../main.dart';
import '../models/contact.dart';
import 'contact_form_screen.dart';

class ScanCardScreen extends StatefulWidget {
  const ScanCardScreen({super.key});

  @override
  State<ScanCardScreen> createState() => _ScanCardScreenState();
}

class _ScanCardScreenState extends State<ScanCardScreen> {
  final _picker = ImagePicker();
  final _recognizer = TextRecognizer(script: TextRecognitionScript.latin);
  // Bahasa Indonesia belum didukung, jadi memakai model bahasa Inggris.
  final _extractor = EntityExtractor(language: EntityExtractorLanguage.english);

  File? _imageFile;
  String _rawText = '';
  bool _scanning = false;

  @override
  void dispose() {
    _recognizer.close();
    _extractor.close();
    super.dispose();
  }

  Future<void> _pickAndScan(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source, imageQuality: 90);
      if (picked == null || picked.path.isEmpty) return;

      final file = File(picked.path);
      if (!await file.exists()) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('File gambar tidak ditemukan.')),
        );
        return;
      }

      if (!mounted) return;
      setState(() {
        _imageFile = file;
        _scanning = true;
        _rawText = '';
      });

      final inputImage = InputImage.fromFilePath(picked.path);
      final recognized = await _recognizer.processImage(inputImage);

      if (!mounted) return;
      setState(() {
        _rawText = recognized.text.trim();
        _scanning = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _scanning = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal memindai gambar: $e')));
    }
  }

  /// Parsing cerdas untuk memetakan hasil OCR ke field Contact
  Contact _parseContactFromText(String text) {
    final lines = text
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    String name = '';
    String company = '';
    String jobTitle = '';
    String phone = '';
    String email = '';
    String website = '';
    final addressParts = <String>[];

    final emailRegex = RegExp(
      r'[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}',
    );
    final phoneRegex = RegExp(r'(\+62|62|0)[0-9\s\-().]{7,15}');
    final webRegex = RegExp(r'(https?:\/\/|www\.)[^\s]+', caseSensitive: false);
    final ignoreRegex = RegExp(
      r'^(id\s*anggota|member\s*id|nik|nip|npwp|telp|phone|hp|wa|email|website|alamat|address)[:.\s]*$',
      caseSensitive: false,
    );
    final companyKeywords = RegExp(
      r'\b(PT|CV|UD|PD|TB|Toko|Firma|Yayasan|Corp|Inc|Ltd|Group|Nusantara|Sejahtera|Mandiri|Abadi|Jaya)\b',
      caseSensitive: false,
    );
    final jobKeywords = RegExp(
      r'\b(Manager|Direktur|Director|Sales|Marketing|Owner|Pemilik|Supervisor|Admin|Staff|Staf|Kepala|CEO|Founder|Purchasing|Supplier|Bagian|Keuangan|Finance)\b',
      caseSensitive: false,
    );
    final addressKeywords = RegExp(
      r'\b(Jl|Jln|Jalan|No|RT|RW|Kel|Kec|Desa|Dusun|Kota|Kab|Kabupaten|Ruko|Komplek|Perum|Blok|Gedung|Lantai|Lt|Kode Pos|St|Street|Ave|Avenue|Road|Rd|Blvd)\b',
      caseSensitive: false,
    );

    final unusedLines = <String>[];

    for (final line in lines) {
      if (ignoreRegex.hasMatch(line)) {
        continue;
      } else if (email.isEmpty && emailRegex.hasMatch(line)) {
        email = emailRegex.firstMatch(line)!.group(0)!;
      } else if (website.isEmpty && webRegex.hasMatch(line)) {
        website = webRegex.firstMatch(line)!.group(0)!;
      } else if (phone.isEmpty && phoneRegex.hasMatch(line)) {
        phone = phoneRegex.firstMatch(line)!.group(0)!.trim();
      } else if (addressKeywords.hasMatch(line)) {
        addressParts.add(line);
      } else if (company.isEmpty && companyKeywords.hasMatch(line)) {
        company = line;
      } else if (jobTitle.isEmpty && jobKeywords.hasMatch(line)) {
        jobTitle = line;
      } else {
        unusedLines.add(line);
      }
    }

    // Prioritaskan baris 2-4 kata huruf alfabet (seperti "DANIEL PATTERSON" / "Budi Santoso") sebagai Nama Lengkap
    final nameCandidateIndex = unusedLines.indexWhere((line) {
      final words = line.split(RegExp(r'\s+'));
      final isLettersOnly = RegExp(r'^[a-zA-Z\s.,]+$').hasMatch(line);
      return isLettersOnly && words.length >= 2 && words.length <= 4;
    });

    if (nameCandidateIndex != -1) {
      name = unusedLines.removeAt(nameCandidateIndex);
    } else if (unusedLines.isNotEmpty) {
      name = unusedLines.removeAt(0);
    }

    // Sisa baris pertama (misalnya nama brand/logo seperti "Brocelle") masuk ke Perusahaan
    if (company.isEmpty && unusedLines.isNotEmpty) {
      company = unusedLines.first;
    }

    return Contact(
      name: name,
      company: company,
      jobTitle: jobTitle,
      phone: phone,
      email: email,
      address: addressParts.join(', '),
      website: website,
      rawText: text,
    );
  }

  /// Telepon, email, website, dan alamat dikenali ML Kit Entity Extraction.
  /// Nama, perusahaan, dan jabatan tetap memakai aturan sendiri.
  Future<Contact> _applyEntities(Contact base) async {
    var phone = '';
    var email = '';
    var website = '';
    var address = '';
    try {
      // Model diunduh otomatis saat pertama dipakai (perlu internet).
      final annotations = await _extractor
          .annotateText(_rawText)
          .timeout(const Duration(seconds: 20));
      for (final a in annotations) {
        for (final entity in a.entities) {
          final value = a.text.trim();
          if (entity.type == EntityType.phone && phone.isEmpty) {
            final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
            if (digits.length >= 8 && digits.length <= 15) phone = value;
          } else if (entity.type == EntityType.email && email.isEmpty) {
            email = value;
          } else if (entity.type == EntityType.url &&
              website.isEmpty &&
              !value.contains('@')) {
            website = value;
          } else if (entity.type == EntityType.address && address.isEmpty) {
            address = value;
          }
        }
      }
    } catch (e) {
      // Model belum ada atau gagal: pakai hasil regex.
      debugPrint('Entity extraction gagal: $e');
    }
    return Contact(
      name: base.name,
      company: base.company,
      jobTitle: base.jobTitle,
      phone: phone.isNotEmpty ? phone : base.phone,
      email: email.isNotEmpty ? email : base.email,
      // Alamat Indonesia sering terpotong, jadi hasil regex diutamakan.
      address: base.address.isNotEmpty ? base.address : address,
      website: website.isNotEmpty ? website : base.website,
      rawText: base.rawText,
    );
  }

  Future<void> _useResult() async {
    if (_scanning) return;
    setState(() => _scanning = true);
    final parsed = await _applyEntities(_parseContactFromText(_rawText));
    if (!mounted) return;
    setState(() => _scanning = false);
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => ContactFormScreen(contact: parsed)),
    );
    if (saved == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.lavender,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Scan Kartu Nama',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 220,
              decoration: BoxDecoration(
                color: AppColors.lavenderSoft,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.lavender.withValues(alpha: 0.4),
                  width: 1.5,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: _imageFile != null
                  ? Image.file(_imageFile!, fit: BoxFit.cover)
                  : const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.credit_card_outlined,
                          size: 56,
                          color: AppColors.lavender,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Ambil foto kartu nama supplier\natau pilih dari galeri',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textSub,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _scanning
                        ? null
                        : () => _pickAndScan(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Kamera'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.yellow,
                      foregroundColor: AppColors.yellowText,
                      elevation: 0,
                      minimumSize: const Size.fromHeight(50),
                      textStyle: const TextStyle(fontWeight: FontWeight.w700),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _scanning
                        ? null
                        : () => _pickAndScan(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Galeri'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (_scanning)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  children: [
                    CircularProgressIndicator(color: AppColors.lavender),
                    SizedBox(height: 12),
                    Text(
                      'Membaca teks pada kartu nama...',
                      style: TextStyle(color: AppColors.textSub),
                    ),
                  ],
                ),
              )
            else if (_imageFile != null) ...[
              const Text(
                'Hasil Teks Terbaca (OCR)',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textTitle,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.lavenderSoft, width: 1.5),
                ),
                child: Text(
                  _rawText.isEmpty
                      ? 'Tidak ada teks yang terbaca. Coba foto ulang di tempat yang lebih terang.'
                      : _rawText,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.5,
                    color: AppColors.textTitle,
                  ),
                ),
              ),
              if (_rawText.isNotEmpty) ...[
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _useResult,
                  icon: const Icon(Icons.auto_fix_high),
                  label: const Text('Isi Form Kontak Otomatis'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}