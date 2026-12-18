import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../main.dart';
import '../models/contact.dart';
import 'contact_form_screen.dart';
import 'item_list_screen.dart';

class ContactDetailScreen extends StatelessWidget {
  final Contact contact;

  const ContactDetailScreen({super.key, required this.contact});

  Future<void> _edit(BuildContext context) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => ContactFormScreen(contact: contact)),
    );
    if (changed == true && context.mounted) {
      Navigator.pop(context, true);
    }
  }

  Future<void> _launchUri(
    BuildContext context,
    Uri uri,
    String errorMessage,
  ) async {
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorMessage)));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorMessage)));
      }
    }
  }

  Future<void> _callPhone(BuildContext context) async {
    final raw = contact.phone.trim();
    if (raw.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nomor telepon belum tersedia')),
      );
      return;
    }
    final cleaned = raw.replaceAll(RegExp(r'[^\d+]'), '');
    await _launchUri(
      context,
      Uri(scheme: 'tel', path: cleaned),
      'Tidak dapat membuka aplikasi Telepon',
    );
  }

  Future<void> _openWhatsApp(BuildContext context) async {
    final raw = contact.phone.trim();
    if (raw.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nomor WhatsApp belum tersedia')),
      );
      return;
    }

    var digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('0')) {
      digits = '62${digits.substring(1)}';
    }

    final uri = Uri.parse('https://wa.me/$digits');
    await _launchUri(context, uri, 'Tidak dapat membuka WhatsApp');
  }

  Future<void> _sendEmail(BuildContext context) async {
    final email = contact.email.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alamat email belum tersedia')),
      );
      return;
    }

    final target = contact.company.isNotEmpty ? contact.company : contact.name;
    final subject = Uri.encodeComponent(
      'Pertanyaan Pengadaan Barang - $target',
    );
    final uri = Uri.parse('mailto:$email?subject=$subject');
    await _launchUri(context, uri, 'Tidak dapat membuka aplikasi Email');
  }

  Future<void> _openWebsite(BuildContext context) async {
    var url = contact.website.trim();
    if (url.isEmpty) return;

    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://$url';
    }

    final uri = Uri.tryParse(url);
    if (uri == null) return;

    await _launchUri(
      context,
      uri,
      'Tidak dapat membuka browser untuk website ini',
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = contact;
    final badge = [
      c.company,
      c.jobTitle,
    ].where((s) => s.isNotEmpty).join(' • ');
    final initial = c.name.isNotEmpty ? c.name[0].toUpperCase() : '?';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.lavender,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Detail Kontak',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton.icon(
              onPressed: () => _edit(context),
              icon: const Icon(Icons.edit_outlined, size: 16),
              label: const Text('Edit'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.lavenderDark,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _card(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 38,
                  backgroundColor: AppColors.lavenderSoft,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: AppColors.lavenderDark,
                      fontWeight: FontWeight.w800,
                      fontSize: 28,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  c.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textTitle,
                  ),
                ),
                if (badge.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.yellow,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      badge,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.yellowText,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Row(
                  children: [
                    _quickAction(
                      Icons.phone_outlined,
                      'Telepon',
                      c.phone.isNotEmpty,
                      () => _callPhone(context),
                    ),
                    const SizedBox(width: 10),
                    _quickAction(
                      Icons.chat_bubble_outline,
                      'WhatsApp',
                      c.phone.isNotEmpty,
                      () => _openWhatsApp(context),
                    ),
                    const SizedBox(width: 10),
                    _quickAction(
                      Icons.mail_outline,
                      'Email',
                      c.email.isNotEmpty,
                      () => _sendEmail(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (c.id != null) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ItemListScreen(
                    supplierId: c.id,
                    supplierName: c.name,
                  ),
                ),
              ),
              icon: const Icon(Icons.inventory_2_outlined, size: 20),
              label: const Text('Lihat Barang dari Supplier Ini'),
            ),
          ],
          const SizedBox(height: 20),
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              'Informasi Kontak',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textSub,
              ),
            ),
          ),
          _card(
            child: Column(
              children: [
                _infoRow(Icons.phone_outlined, 'Nomor Telepon / WA', c.phone),
                _divider(),
                _infoRow(Icons.mail_outline, 'Email', c.email),
                _divider(),
                _infoRow(Icons.location_on_outlined, 'Alamat', c.address),
                _divider(),
                _infoRow(
                  Icons.language,
                  'Website',
                  c.website,
                  onTap: c.website.isNotEmpty
                      ? () => _openWebsite(context)
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _quickAction(
    IconData icon,
    String label,
    bool enabled,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: Material(
        color: enabled
            ? AppColors.lavenderSoft
            : AppColors.lavenderSoft.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              children: [
                Icon(
                  icon,
                  color: enabled
                      ? AppColors.lavenderDark
                      : AppColors.textSub.withValues(alpha: 0.5),
                  size: 22,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: enabled
                        ? AppColors.lavenderDark
                        : AppColors.textSub.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(
    IconData icon,
    String label,
    String value, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.lavenderSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: AppColors.lavender),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSub,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value.isEmpty ? '-' : value,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: onTap != null
                          ? AppColors.lavenderDark
                          : AppColors.textTitle,
                      decoration: onTap != null
                          ? TextDecoration.underline
                          : TextDecoration.none,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(
                Icons.open_in_new,
                size: 16,
                color: AppColors.lavender,
              ),
          ],
        ),
      ),
    );
  }

  Widget _divider() => const Divider(height: 1, color: AppColors.border);
}
