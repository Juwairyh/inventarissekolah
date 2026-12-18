import 'package:flutter/material.dart';

import '../main.dart';
import '../models/contact.dart';
import '../models/item.dart';
import '../services/api_service.dart';

class ItemFormScreen extends StatefulWidget {
  /// null = mode tambah, ada isi = mode edit
  final Item? item;

  /// Supplier yang sudah terpilih saat form dibuka dari halaman supplier.
  final int? initialSupplierId;

  const ItemFormScreen({super.key, this.item, this.initialSupplierId});

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _api = ApiService();
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _code;
  late final TextEditingController _name;
  late final TextEditingController _quantity;
  late final TextEditingController _location;

  late String _condition;
  late String _source;
  int? _supplierId;

  List<Contact> _suppliers = [];
  bool _saving = false;

  bool get _isEdit => widget.item?.id != null;

  @override
  void initState() {
    super.initState();
    final i = widget.item;
    _code = TextEditingController(text: i?.code ?? '');
    _name = TextEditingController(text: i?.name ?? '');
    _quantity = TextEditingController(text: '${i?.quantity ?? 1}');
    _location = TextEditingController(text: i?.location ?? '');
    _condition = i?.condition ?? Item.conditions.first;
    _source = i?.source ?? Item.sources.first;
    _supplierId = i?.supplierId ?? widget.initialSupplierId;
    _loadSuppliers();
  }

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    _quantity.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _loadSuppliers() async {
    try {
      final data = await _api.getContacts();
      if (!mounted) return;
      setState(() {
        _suppliers = data;
        // supplier yang sudah dihapus tidak boleh tetap terpilih
        if (_supplierId != null && !data.any((c) => c.id == _supplierId)) {
          _supplierId = null;
        }
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final item = Item(
      id: widget.item?.id,
      code: _code.text.trim(),
      name: _name.text.trim(),
      quantity: int.tryParse(_quantity.text.trim()) ?? 0,
      condition: _condition,
      location: _location.text.trim(),
      source: _source,
      supplierId: _source == 'Pembelian' ? _supplierId : null,
    );

    try {
      if (_isEdit) {
        await _api.updateItem(item);
      } else {
        await _api.createItem(item);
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
          _isEdit ? 'Edit Barang' : 'Tambah Barang',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          children: [
            _labeled(
              'Kode Barang',
              TextFormField(
                controller: _code,
                readOnly: _isEdit,
                style: _isEdit
                    ? const TextStyle(color: AppColors.textSub)
                    : null,
                decoration: InputDecoration(
                  hintText: 'Kosongkan untuk dibuat otomatis (BRG-001)',
                  helperText: _isEdit ? 'Kode barang tidak bisa diubah' : null,
                  filled: true,
                  fillColor: _isEdit ? AppColors.lavenderSoft : Colors.white,
                  prefixIcon: const Icon(Icons.qr_code_2,
                      color: AppColors.lavender),
                ),
              ),
            ),
            _labeled(
              'Nama Barang *',
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(
                  hintText: 'Contoh: Papan tulis',
                  prefixIcon:
                      Icon(Icons.inventory_2_outlined, color: AppColors.lavender),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Nama barang wajib diisi'
                    : null,
              ),
            ),
            _labeled(
              'Jumlah *',
              TextFormField(
                controller: _quantity,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: 'Contoh: 5',
                  prefixIcon: Icon(Icons.numbers, color: AppColors.lavender),
                ),
                validator: (v) {
                  final n = int.tryParse((v ?? '').trim());
                  if (n == null || n < 0) return 'Isi jumlah dengan angka';
                  return null;
                },
              ),
            ),
            _labeled(
              'Kondisi *',
              DropdownButtonFormField<String>(
                initialValue: _condition,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.fact_check_outlined,
                      color: AppColors.lavender),
                ),
                items: [
                  for (final c in Item.conditions)
                    DropdownMenuItem(value: c, child: Text(c)),
                ],
                onChanged: (v) => setState(() => _condition = v ?? _condition),
              ),
            ),
            _labeled(
              'Lokasi / Ruangan *',
              TextFormField(
                controller: _location,
                decoration: const InputDecoration(
                  hintText: 'Contoh: Lab Komputer, Kelas 7A, Gudang',
                  prefixIcon: Icon(Icons.location_on_outlined,
                      color: AppColors.lavender),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Lokasi wajib diisi'
                    : null,
              ),
            ),
            _labeled(
              'Sumber Barang *',
              DropdownButtonFormField<String>(
                initialValue: _source,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.move_to_inbox_outlined,
                      color: AppColors.lavender),
                ),
                items: [
                  for (final s in Item.sources)
                    DropdownMenuItem(value: s, child: Text(s)),
                ],
                onChanged: (v) => setState(() => _source = v ?? _source),
              ),
            ),
            if (_source == 'Pembelian')
              _labeled(
                'Supplier (opsional)',
                DropdownButtonFormField<int?>(
                  // key berubah saat daftar supplier selesai dimuat,
                  // supaya nilai awal dipasang ulang dengan benar
                  key: ValueKey('supplier-${_suppliers.length}'),
                  initialValue: _suppliers.any((c) => c.id == _supplierId)
                      ? _supplierId
                      : null,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    hintText: 'Pilih supplier',
                    prefixIcon:
                        Icon(Icons.store_outlined, color: AppColors.lavender),
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('- Tanpa supplier -'),
                    ),
                    for (final c in _suppliers)
                      DropdownMenuItem<int?>(
                        value: c.id,
                        child: Text(
                          c.company.isNotEmpty
                              ? '${c.name} (${c.company})'
                              : c.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() => _supplierId = v),
                ),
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
                : const Text('Simpan Barang'),
          ),
        ),
      ),
    );
  }

  Widget _labeled(String label, Widget field) {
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
          field,
        ],
      ),
    );
  }
}
