<?php

namespace App\Models;

use CodeIgniter\Model;

class ItemModel extends Model
{
    protected $table         = 'items';
    protected $primaryKey    = 'id';
    protected $returnType    = 'array';
    protected $allowedFields = [
        'code', 'name', 'quantity', 'item_condition', 'location',
        'source', 'supplier_id', 'updated_at',
    ];
    protected $afterFind = ['castRows'];

    /** Satu barang beserta nama suppliernya (supplier boleh kosong). */
    public function findWithSupplier(int $id): ?array
    {
        return $this->select('items.*, contacts.name AS supplier_name')
            ->join('contacts', 'contacts.id = items.supplier_id', 'left')
            ->where('items.id', $id)
            ->first();
    }

    /** Aplikasi Flutter mengharapkan angka berupa int, bukan string. */
    protected function castRows(array $event): array
    {
        $cast = static function (array $row): array {
            if (isset($row['id'])) {
                $row['id'] = (int) $row['id'];
            }
            if (isset($row['quantity'])) {
                $row['quantity'] = (int) $row['quantity'];
            }
            if (array_key_exists('supplier_id', $row)) {
                $row['supplier_id'] = $row['supplier_id'] === null ? null : (int) $row['supplier_id'];
            }
            if (array_key_exists('supplier_name', $row)) {
                $row['supplier_name'] = $row['supplier_name'] ?? '';
            }

            return $row;
        };

        if (! empty($event['data'])) {
            $event['data'] = $event['singleton']
                ? $cast($event['data'])
                : array_map($cast, $event['data']);
        }

        return $event;
    }
}
