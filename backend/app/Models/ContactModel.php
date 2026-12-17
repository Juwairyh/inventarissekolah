<?php

namespace App\Models;

use CodeIgniter\Model;

class ContactModel extends Model
{
    protected $table         = 'contacts';
    protected $primaryKey    = 'id';
    protected $returnType    = 'array';
    protected $allowedFields = [
        'name', 'company', 'job_title', 'phone', 'email',
        'address', 'website', 'raw_text', 'updated_at',
    ];
    protected $afterFind = ['castRows'];

    /** Aplikasi Flutter mengharapkan id berupa angka (MySQL mengembalikan string). */
    protected function castRows(array $event): array
    {
        $cast = static function (array $row): array {
            $row['id']       = (int) $row['id'];
            $row['raw_text'] = $row['raw_text'] ?? '';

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
