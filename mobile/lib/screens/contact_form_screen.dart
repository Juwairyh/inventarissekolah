import 'package:flutter/material.dart';

import '../main.dart';
import '../models/contact.dart';
import '../services/api_service.dart';

class ContactFormScreen extends StatefulWidget {
  /// null = mode tambah, ada isi = mode edit
  final Contact? contact;

  const ContactFormScreen({super.key, this.contact});

  @override
  State<ContactFormScreen> createState() => _ContactFormScreenState();
}

class _ContactFormScreenState extends State<ContactFormScreen> {
  final _api = ApiService();
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _company;
  late final TextEditingController _jobTitle;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _address;
  late final TextEditingController _website;

  bool _saving = false;

  bool get _isEdit => widget.contact?.id != null;

  @override
  void initState() {
    super.initState();
    final c = widget.contact;
    _name = TextEditingController(text: c?.name ?? '');
    _company = TextEditingController(text: c?.company ?? '');
    _jobTitle = TextEditingController(text: c?.jobTitle ?? '');
    _phone = TextEditingController(text: c?.phone ?? '');
    _email = TextEditingController(text: c?.email ?? '');
    _address = TextEditingController(text: c?.address ?? '');
    _website = TextEditingController(text: c?.website ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _company.dispose();
    _jobTitle.dispose();
    _phone.dispose();
    _email.dispose();
    _address.dispose();
    _website.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final contact = Contact(
      id: widget.contact?.id,
      name: _name.text.trim(),
      company: _company.text.trim(),
      jobTitle: _jobTitle.text.trim(),
      phone: _phone.text.trim(),
      email: _email.text.trim(),
      address: _address.text.trim(),
      website: _website.text.trim(),
      rawText: widget.contact?.rawText ?? '',
    );

    try {
      if (_isEdit) {
        await _api.updateContact(contact);
      } else {
        await _api.createContact(contact);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _saving = false);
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
        title: Text(
          _isEdit ? 'Edit Kontak' : 'Tambah Kontak',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          children: [
            _field(
              _name,
              'Nama Lengkap *',
              'Contoh: Budi Santoso',
              Icons.person_outline,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
            ),
            _field(
              _company,
              'Perusahaan / Instansi',
              'Contoh: PT Pustaka Nusantara',
              Icons.business_outlined,
            ),
            _field(
              _jobTitle,
              'Jabatan',
              'Contoh: Sales Manager',
              Icons.badge_outlined,
            ),
            _field(
              _phone,
              'Nomor Telepon / WA',
              '0812-3456-7890',
              Icons.phone_outlined,
              keyboard: TextInputType.phone,
              validator: (v) {
                final s = (v ?? '').trim();
                if (s.isEmpty) return null;
                final digits = s.replaceAll(RegExp(r'[\s\-\(\)\+]'), '');
                if (!RegExp(r'^\d{8,15}$').hasMatch(digits)) {
                  return 'Nomor telepon tidak valid';
                }
                return null;
              },
            ),
            _field(
              _email,
              'Email',
              'budi@perusahaan.co.id',
              Icons.mail_outline,
              keyboard: TextInputType.emailAddress,
              validator: (v) {
                final s = (v ?? '').trim();
                if (s.isEmpty) return null;
                if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(s)) {
                  return 'Format email tidak valid';
                }
                return null;
              },
            ),
            _field(
              _address,
              'Alamat',
              'Jl. Merdeka No. 45, Bandung',
              Icons.location_on_outlined,
              maxLines: 3,
            ),
            _field(
              _website,
              'Website',
              'https://perusahaan.co.id',
              Icons.language,
              keyboard: TextInputType.url,
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: Colors.white,
                    ),
                  )
                : const Text('Simpan Kontak'),
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String label,
    String hint,
    IconData icon, {
    TextInputType? keyboard,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 6),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textTitle,
              ),
            ),
          ),
          TextFormField(
            controller: ctrl,
            keyboardType: keyboard,
            maxLines: maxLines,
            validator: validator,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: Icon(icon, color: AppColors.lavender),
            ),
          ),
        ],
      ),
    );
  }
}
