<?php

namespace App\Database\Migrations;

use CodeIgniter\Database\Migration;
use CodeIgniter\Database\RawSql;

class CreateContacts extends Migration
{
    public function up()
    {
        $text = static fn (int $length) => [
            'type' => 'VARCHAR', 'constraint' => $length, 'default' => '',
        ];
        $time = [
            'type' => 'DATETIME', 'default' => new RawSql('CURRENT_TIMESTAMP'),
        ];

        $this->forge->addField([
            'id'         => ['type' => 'INTEGER', 'auto_increment' => true],
            'name'       => ['type' => 'VARCHAR', 'constraint' => 255],
            'company'    => $text(255),
            'job_title'  => $text(255),
            'phone'      => $text(100),
            'email'      => $text(255),
            'address'    => $text(1000),
            'website'    => $text(255),
            'raw_text'   => ['type' => 'TEXT', 'null' => true],
            'created_at' => $time,
            'updated_at' => $time,
        ]);
        $this->forge->addPrimaryKey('id');
        // true = lewati kalau tabel sudah ada (mis. contacts.db lama dari Express)
        $this->forge->createTable('contacts', true);
    }

    public function down()
    {
        $this->forge->dropTable('contacts', true);
    }
}
