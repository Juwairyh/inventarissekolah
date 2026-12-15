import 'package:flutter/material.dart';

import '../services/api_service.dart';

Future<bool> showServerUrlDialog(BuildContext context) async {
  final currentUrl = await ApiService.getBaseUrl();
  if (!context.mounted) return false;

  final controller = TextEditingController(text: currentUrl);
  final formKey = GlobalKey<FormState>();

  final saved = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Pengaturan Server Backend'),
      content: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Masukkan alamat IP & port server (contoh: http://192.168.43.10:3000):',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: controller,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Base URL Server',
                hintText: 'http://192.168.1.8:3000',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) {
                  return 'URL server tidak boleh kosong';
                }
                final normalized = ApiService.normalizeBaseUrl(text);
                final uri = Uri.tryParse(normalized);
                if (uri == null || !uri.hasAuthority) {
                  return 'Format URL tidak valid';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () async {
            await ApiService.resetBaseUrl();
            if (ctx.mounted) Navigator.pop(ctx, true);
          },
          child: const Text('Reset'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () async {
            if (!(formKey.currentState?.validate() ?? false)) return;
            await ApiService.setBaseUrl(controller.text);
            if (ctx.mounted) Navigator.pop(ctx, true);
          },
          child: const Text('Simpan'),
        ),
      ],
    ),
  );

  controller.dispose();
  return saved ?? false;
}
