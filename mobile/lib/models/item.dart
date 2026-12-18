class Item {
  static const conditions = ['Baik', 'Rusak Ringan', 'Rusak Berat'];
  static const sources = ['Pembelian', 'Hibah', 'Bantuan BOS', 'Barang Lama'];

  final int? id;
  final String code;
  final String name;
  final int quantity;
  final String condition;
  final String location;
  final String source;
  final int? supplierId;
  final String supplierName;

  Item({
    this.id,
    this.code = '',
    required this.name,
    this.quantity = 1,
    this.condition = 'Baik',
    this.location = '',
    this.source = 'Pembelian',
    this.supplierId,
    this.supplierName = '',
  });

  factory Item.fromJson(Map<String, dynamic> j) => Item(
        id: j['id'] as int?,
        code: (j['code'] ?? '') as String,
        name: (j['name'] ?? '') as String,
        quantity: (j['quantity'] ?? 0) as int,
        condition: (j['item_condition'] ?? 'Baik') as String,
        location: (j['location'] ?? '') as String,
        source: (j['source'] ?? 'Pembelian') as String,
        supplierId: j['supplier_id'] as int?,
        supplierName: (j['supplier_name'] ?? '') as String,
      );

  Map<String, dynamic> toJson() => {
        'code': code,
        'name': name,
        'quantity': quantity,
        'item_condition': condition,
        'location': location,
        'source': source,
        'supplier_id': supplierId,
      };
}
