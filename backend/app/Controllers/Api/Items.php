<?php

namespace App\Controllers\Api;

use App\Controllers\BaseController;
use App\Models\ItemModel;
use CodeIgniter\Database\RawSql;
use CodeIgniter\HTTP\Exceptions\HTTPException;
use CodeIgniter\HTTP\ResponseInterface;

class Items extends BaseController
{
    private const CONDITIONS = ['Baik', 'Rusak Ringan', 'Rusak Berat'];
    private const SOURCES    = ['Pembelian', 'Hibah', 'Bantuan BOS', 'Barang Lama'];

    // GET /api/items?search=&condition=&supplier_id=&page=&limit=
    public function index(): ResponseInterface
    {
        $search     = $this->query('search');
        $condition  = $this->query('condition');
        $supplierId = (int) $this->query('supplier_id');
        $page       = max((int) $this->query('page') ?: 1, 1);
        $limit      = max(min((int) $this->query('limit') ?: 20, 100), 1);

        $model = new ItemModel();
        $model->select('items.*, contacts.name AS supplier_name')
            ->join('contacts', 'contacts.id = items.supplier_id', 'left');

        if ($search !== '') {
            $model->groupStart()
                ->like('items.name', $search)
                ->orLike('items.code', $search)
                ->orLike('items.location', $search)
                ->groupEnd();
        }
        if (in_array($condition, self::CONDITIONS, true)) {
            $model->where('items.item_condition', $condition);
        }
        if ($supplierId > 0) {
            $model->where('items.supplier_id', $supplierId);
        }

        $data = $model->orderBy('items.name', 'ASC')->findAll($limit, ($page - 1) * $limit);

        return $this->response->setJSON(['page' => $page, 'limit' => $limit, 'data' => $data]);
    }

    // GET /api/items/{id}
    public function show(string $id): ResponseInterface
    {
        $row = (new ItemModel())->findWithSupplier((int) $id);

        return $row === null ? $this->notFound() : $this->response->setJSON($row);
    }

    // POST /api/items
    public function create(): ResponseInterface
    {
        $input  = $this->input();
        $errors = $this->errors($input, null);
        if ($errors !== []) {
            return $this->invalid($errors);
        }

        if ($input['code'] === '') {
            $input['code'] = $this->nextCode();
        }

        $model = new ItemModel();
        $id    = $model->insert($input);

        return $this->response->setStatusCode(201)->setJSON($model->findWithSupplier((int) $id));
    }

    // PUT /api/items/{id}
    public function update(string $id): ResponseInterface
    {
        $model = new ItemModel();
        if ($model->find((int) $id) === null) {
            return $this->notFound();
        }

        $input  = $this->input();
        $errors = $this->errors($input, (int) $id);
        if ($errors !== []) {
            return $this->invalid($errors);
        }

        if ($input['code'] === '') {
            $input['code'] = $this->nextCode();
        }

        $input['updated_at'] = new RawSql('CURRENT_TIMESTAMP');
        $model->update((int) $id, $input);

        return $this->response->setJSON($model->findWithSupplier((int) $id));
    }

    // DELETE /api/items/{id}
    public function delete(string $id): ResponseInterface
    {
        $model = new ItemModel();
        if ($model->find((int) $id) === null) {
            return $this->notFound();
        }

        $model->delete((int) $id);

        return $this->response->setJSON(['message' => 'Barang dihapus']);
    }

    private function query(string $key): string
    {
        $value = $this->request->getGet($key);

        return is_string($value) ? $value : '';
    }

    /** Body JSON; field yang tidak dikirim diberi nilai bawaan. */
    private function input(): array
    {
        try {
            $body = $this->request->getJSON(true);
        } catch (HTTPException) {
            $body = null;
        }
        $body = is_array($body) ? $body : [];

        $text = static function (mixed $value): string {
            return is_scalar($value) ? trim((string) $value) : '';
        };

        $source     = $text($body['source'] ?? 'Pembelian');
        $supplierId = (int) $text($body['supplier_id'] ?? 0);

        return [
            'code'           => $text($body['code'] ?? ''),
            'name'           => $text($body['name'] ?? ''),
            'quantity'       => is_numeric($body['quantity'] ?? null) ? (int) $body['quantity'] : -1,
            'item_condition' => $text($body['item_condition'] ?? ''),
            'location'       => $text($body['location'] ?? ''),
            'source'         => $source,
            // supplier hanya berlaku untuk barang hasil pembelian
            'supplier_id'    => ($source === 'Pembelian' && $supplierId > 0) ? $supplierId : null,
        ];
    }

    private function errors(array $input, ?int $ignoreId): array
    {
        $errors = [];

        if ($input['name'] === '') {
            $errors[] = 'Nama barang wajib diisi';
        }
        if ($input['quantity'] < 0) {
            $errors[] = 'Jumlah wajib diisi dan tidak boleh negatif';
        }
        if (! in_array($input['item_condition'], self::CONDITIONS, true)) {
            $errors[] = 'Kondisi harus: ' . implode(', ', self::CONDITIONS);
        }
        if ($input['location'] === '') {
            $errors[] = 'Lokasi/ruangan wajib diisi';
        }
        if (! in_array($input['source'], self::SOURCES, true)) {
            $errors[] = 'Sumber harus: ' . implode(', ', self::SOURCES);
        }

        if ($input['supplier_id'] !== null) {
            $exists = db_connect()->table('contacts')->where('id', $input['supplier_id'])->countAllResults() > 0;
            if (! $exists) {
                $errors[] = 'Supplier tidak ditemukan';
            }
        }

        if ($input['code'] !== '') {
            $builder = db_connect()->table('items')->where('code', $input['code']);
            if ($ignoreId !== null) {
                $builder->where('id !=', $ignoreId);
            }
            if ($builder->countAllResults() > 0) {
                $errors[] = 'Kode barang sudah dipakai';
            }
        }

        return $errors;
    }

    /** Kode otomatis: BRG-001, BRG-002, ... (lewati yang sudah terpakai). */
    private function nextCode(): string
    {
        $db   = db_connect();
        $last = $db->table('items')->selectMax('id')->get()->getRow();
        $n    = ((int) ($last->id ?? 0)) + 1;

        do {
            $code   = sprintf('BRG-%03d', $n++);
            $exists = $db->table('items')->where('code', $code)->countAllResults() > 0;
        } while ($exists);

        return $code;
    }

    private function invalid(array $errors): ResponseInterface
    {
        return $this->response->setStatusCode(400)
            ->setJSON(['message' => 'Validasi gagal', 'errors' => $errors]);
    }

    private function notFound(): ResponseInterface
    {
        return $this->response->setStatusCode(404)->setJSON(['message' => 'Barang tidak ditemukan']);
    }
}
