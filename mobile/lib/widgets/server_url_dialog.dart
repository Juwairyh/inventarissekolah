import 'package:flutter/material.dart';

import '../services/api_service.dart';

Future<bool> showServerUrlDialog(BuildContext context) async {
  final currentUrl = await ApiService.getBaseUrl();
  if (!context.mounted) return false;

  final saved = await showDialog<bool>(
    context: context,
    builder: (_) => _ServerUrlDialog(initialUrl: currentUrl),
  );

  return saved ?? false;
}

class _ServerUrlDialog extends StatefulWidget {
  const _ServerUrlDialog({required this.initialUrl});

  final String initialUrl;

  @override
  State<_ServerUrlDialog> createState() => _ServerUrlDialogState();
}

class _ServerUrlDialogState extends State<_ServerUrlDialog> {
  late final TextEditingController _controller;
  final _formKey = GlobalKey<FormState>();
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialUrl);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onReset() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      await ApiService.resetBaseUrl();
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _onSave() async {
    if (_submitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _submitting = true);
    try {
      await ApiService.setBaseUrl(_controller.text.trim());
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Pengaturan Server Backend'),
      content: Form(
        key: _formKey,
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
              controller: _controller,
              enabled: !_submitting,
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
          onPressed: _submitting ? null : _onReset,
          child: const Text('Reset'),
        ),
        TextButton(
          onPressed: _submitting
              ? null
              : () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _submitting ? null : _onSave,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
