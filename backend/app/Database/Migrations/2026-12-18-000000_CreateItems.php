<?php

namespace App\Database\Migrations;

use CodeIgniter\Database\Migration;
use CodeIgniter\Database\RawSql;

class CreateItems extends Migration
{
    public function up()
    {
        $time = [
            'type' => 'DATETIME', 'default' => new RawSql('CURRENT_TIMESTAMP'),
        ];

        $this->forge->addField([
            'id'             => ['type' => 'INTEGER', 'auto_increment' => true],
            'code'           => ['type' => 'VARCHAR', 'constraint' => 50],
            'name'           => ['type' => 'VARCHAR', 'constraint' => 255],
            'quantity'       => ['type' => 'INTEGER', 'default' => 1],
            'item_condition' => ['type' => 'VARCHAR', 'constraint' => 30, 'default' => 'Baik'],
            'location'       => ['type' => 'VARCHAR', 'constraint' => 255, 'default' => ''],
            'source'         => ['type' => 'VARCHAR', 'constraint' => 50, 'default' => 'Pembelian'],
            // diisi hanya kalau sumbernya Pembelian; kosong (NULL) untuk hibah/BOS/barang lama
            'supplier_id'    => ['type' => 'INTEGER', 'null' => true],
            'created_at'     => $time,
            'updated_at'     => $time,
        ]);
        $this->forge->addPrimaryKey('id');
        $this->forge->addUniqueKey('code');
        $this->forge->addKey('supplier_id');
        $this->forge->createTable('items', true);
    }

    public function down()
    {
        $this->forge->dropTable('items', true);
    }
}
