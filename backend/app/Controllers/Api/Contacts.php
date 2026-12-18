<?php

namespace App\Controllers\Api;

use App\Controllers\BaseController;
use App\Models\ContactModel;
use CodeIgniter\Database\RawSql;
use CodeIgniter\HTTP\Exceptions\HTTPException;
use CodeIgniter\HTTP\ResponseInterface;

class Contacts extends BaseController
{
    private const FIELDS = ['name', 'company', 'job_title', 'phone', 'email', 'address', 'website', 'raw_text'];

    // GET /api/contacts?search=&page=&limit=
    public function index(): ResponseInterface
    {
        $search = $this->query('search');
        $page   = max((int) $this->query('page') ?: 1, 1);
        $limit  = max(min((int) $this->query('limit') ?: 20, 100), 1);

        $model = new ContactModel();

        if ($search !== '') {
            $model->groupStart()
                ->like('name', $search)
                ->orLike('company', $search)
                ->orLike('phone', $search)
                ->orLike('email', $search)
                ->groupEnd();
        }

        $data = $model->orderBy('name', 'ASC')->findAll($limit, ($page - 1) * $limit);

        return $this->response->setJSON(['page' => $page, 'limit' => $limit, 'data' => $data]);
    }

    // GET /api/contacts/check?phone=&email=
    public function check(): ResponseInterface
    {
        $phone = $this->query('phone');
        $email = $this->query('email');
        $found = [];

        if ($phone !== '' || $email !== '') {
            $model = new ContactModel();
            $model->groupStart();
            if ($phone !== '') {
                $model->orWhere('phone', $phone);
            }
            if ($email !== '') {
                $model->orWhere('email', $email);
            }
            $found = $model->groupEnd()->findAll();
        }

        return $this->response->setJSON(['duplicate' => $found !== [], 'matches' => $found]);
    }

    // GET /api/contacts/{id}
    public function show(string $id): ResponseInterface
    {
        $row = (new ContactModel())->find((int) $id);

        return $row === null ? $this->notFound() : $this->response->setJSON($row);
    }

    // POST /api/contacts
    public function create(): ResponseInterface
    {
        $input  = $this->input();
        $errors = $this->errors($input);
        if ($errors !== []) {
            return $this->invalid($errors);
        }

        $model = new ContactModel();
        $id    = $model->insert($input);

        return $this->response->setStatusCode(201)->setJSON($model->find($id));
    }

    // PUT /api/contacts/{id}
    public function update(string $id): ResponseInterface
    {
        $input  = $this->input();
        $errors = $this->errors($input);
        if ($errors !== []) {
            return $this->invalid($errors);
        }

        $model = new ContactModel();
        if ($model->find((int) $id) === null) {
            return $this->notFound();
        }

        unset($input['raw_text']); // hasil scan asli tidak diubah
        $input['updated_at'] = new RawSql('CURRENT_TIMESTAMP');
        $model->update((int) $id, $input);

        return $this->response->setJSON($model->find((int) $id));
    }

    // DELETE /api/contacts/{id}
    public function delete(string $id): ResponseInterface
    {
        $model = new ContactModel();
        if ($model->find((int) $id) === null) {
            return $this->notFound();
        }

        // barang dari supplier ini tetap tersimpan, hanya hubungan ke supplier dilepas
        db_connect()->table('items')->where('supplier_id', (int) $id)->update(['supplier_id' => null]);

        $model->delete((int) $id);

        return $this->response->setJSON(['message' => 'Kontak dihapus']);
    }

    private function query(string $key): string
    {
        $value = $this->request->getGet($key);

        return is_string($value) ? $value : '';
    }

    /** Body JSON; field yang tidak dikirim menjadi string kosong. */
    private function input(): array
    {
        try {
            $body = $this->request->getJSON(true);
        } catch (HTTPException) {
            $body = null;
        }

        $input = [];

        foreach (self::FIELDS as $field) {
            $value         = is_array($body) ? ($body[$field] ?? '') : '';
            $input[$field] = is_scalar($value) ? (string) $value : '';
        }

        $input['name'] = trim($input['name']);

        return $input;
    }

    private function errors(array $input): array
    {
        $errors = [];
        if ($input['name'] === '') {
            $errors[] = 'Nama wajib diisi';
        }
        if ($input['email'] !== '' && ! preg_match('/^[^\s@]+@[^\s@]+\.[^\s@]+$/D', $input['email'])) {
            $errors[] = 'Format email tidak valid';
        }

        return $errors;
    }

    private function invalid(array $errors): ResponseInterface
    {
        return $this->response->setStatusCode(400)
            ->setJSON(['message' => 'Validasi gagal', 'errors' => $errors]);
    }

    private function notFound(): ResponseInterface
    {
        return $this->response->setStatusCode(404)->setJSON(['message' => 'Kontak tidak ditemukan']);
    }
}
