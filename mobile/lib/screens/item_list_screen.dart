import 'package:flutter/material.dart';

import '../main.dart';
import '../models/item.dart';
import '../services/api_service.dart';
import '../widgets/server_url_dialog.dart';
import 'item_detail_screen.dart';
import 'item_form_screen.dart';

class ItemListScreen extends StatefulWidget {
  /// Kalau diisi, hanya barang dari supplier ini yang ditampilkan.
  final int? supplierId;
  final String? supplierName;

  const ItemListScreen({super.key, this.supplierId, this.supplierName});

  @override
  State<ItemListScreen> createState() => _ItemListScreenState();
}

class _ItemListScreenState extends State<ItemListScreen> {
  final _api = ApiService();
  final _searchCtrl = TextEditingController();
  List<Item> _items = [];
  bool _loading = true;
  String? _error;
  String? _condition; // null = semua kondisi

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openServerSettings() async {
    final updated = await showServerUrlDialog(context);
    if (updated && mounted) {
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Alamat server diperbarui')));
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _api.getItems(
        search: _searchCtrl.text.trim(),
        condition: _condition,
        supplierId: widget.supplierId,
      );
      if (!mounted) return;
      setState(() => _items = data);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openForm([Item? item]) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ItemFormScreen(
          item: item,
          initialSupplierId: widget.supplierId,
        ),
      ),
    );
    if (changed == true) _load();
  }

  Future<void> _openDetail(Item item) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ItemDetailScreen(
          item: item,
          initialSupplierId: widget.supplierId,
        ),
      ),
    );
    if (changed == true) _load();
  }

  Future<void> _delete(Item item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus barang?'),
        content: Text('${item.name} akan dihapus dari inventaris.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _api.deleteItem(item.id!);
      _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _load(),
              decoration: InputDecoration(
                hintText: 'Cari nama, kode, atau lokasi...',
                prefixIcon: const Icon(Icons.search, color: AppColors.lavender),
                filled: true,
                fillColor: AppColors.lavenderSoft,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide:
                      const BorderSide(color: AppColors.lavender, width: 1.4),
                ),
              ),
            ),
          ),
          _buildFilters(),
          Expanded(child: _buildBody()),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            onPressed: () => _openForm(),
            icon: const Icon(Icons.add, size: 20),
            label: const Text('Tambah Barang'),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final title = widget.supplierName != null
        ? 'Barang dari ${widget.supplierName}'
        : 'Inventaris Sekolah';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        6,
        MediaQuery.of(context).padding.top + 14,
        16,
        22,
      ),
      decoration: const BoxDecoration(
        color: AppColors.lavender,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Row(
        children: [
          if (widget.supplierId != null)
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back, color: Colors.white),
            )
          else
            const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.yellow,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${_items.length} Barang',
              style: const TextStyle(
                color: AppColors.yellowText,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (widget.supplierId == null)
            IconButton(
              onPressed: _openServerSettings,
              tooltip: 'Pengaturan Server',
              icon: const Icon(Icons.settings, color: Colors.white, size: 22),
            ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    final options = <String?>[null, ...Item.conditions];
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final value = options[i];
          final selected = _condition == value;
          return ChoiceChip(
            label: Text(value ?? 'Semua'),
            selected: selected,
            showCheckmark: false,
            selectedColor: AppColors.lavender,
            backgroundColor: Colors.white,
            side: const BorderSide(color: AppColors.border),
            labelStyle: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 12,
              color: selected ? Colors.white : AppColors.textSub,
            ),
            onSelected: (_) {
              setState(() => _condition = value);
              _load();
            },
          );
        },
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.lavender),
      );
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 48, color: AppColors.textSub),
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSub),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _load,
                style: FilledButton.styleFrom(minimumSize: const Size(140, 44)),
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }
    if (_items.isEmpty) {
      final filtering =
          _searchCtrl.text.trim().isNotEmpty || _condition != null;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: AppColors.lavenderSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  filtering ? Icons.search_off : Icons.inventory_2_outlined,
                  size: 34,
                  color: AppColors.lavender,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                filtering ? 'Barang tidak ditemukan' : 'Belum ada barang',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textTitle,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                filtering
                    ? 'Coba kata kunci atau filter lain.'
                    : 'Tekan Tambah Barang untuk mencatat barang pertama.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSub),
              ),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      color: AppColors.lavender,
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        itemCount: _items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _buildCard(_items[i]),
      ),
    );
  }

  (Color, Color) _conditionColors(String condition) {
    switch (condition) {
      case 'Baik':
        return (const Color(0xFFD1FAE5), const Color(0xFF065F46));
      case 'Rusak Ringan':
        return (AppColors.yellow, AppColors.yellowText);
      default:
        return (const Color(0xFFFEE2E2), const Color(0xFF991B1B));
    }
  }

  Widget _infoLine(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.lavender),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, color: AppColors.textSub),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(Item item) {
    final (badgeBg, badgeFg) = _conditionColors(item.condition);
    final sourceText = item.supplierName.isNotEmpty
        ? '${item.source} • ${item.supplierName}'
        : item.source;

    return Container(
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _openDetail(item),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.lavenderSoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${item.quantity}',
                        style: const TextStyle(
                          color: AppColors.lavenderDark,
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                        ),
                      ),
                      const Text(
                        'unit',
                        style:
                            TextStyle(color: AppColors.textSub, fontSize: 10),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textTitle,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: badgeBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              item.condition,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: badgeFg,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            item.code,
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textSub),
                          ),
                        ],
                      ),
                      _infoLine(Icons.location_on_outlined,
                          item.location.isEmpty ? '-' : item.location),
                      _infoLine(Icons.move_to_inbox_outlined, sourceText),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: const BoxDecoration(
                    color: AppColors.lavenderSoft,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.delete_outline,
                        size: 20, color: AppColors.textSub),
                    onPressed: () => _delete(item),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
