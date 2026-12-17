# Backend Scan Kartu Nama (CodeIgniter 4)

Pengganti backend Express di folder `../backend`. Endpoint dan bentuk JSON-nya
sama, jadi aplikasi Flutter tidak perlu diubah.

## Menjalankan
Butuh PHP 8.2+ (ekstensi intl, mbstring, sqlite3) dan Composer.

    composer install
    php spark migrate
    php spark serve --host 0.0.0.0 --port 3000

Database default: SQLite di `writable/contacts.db`.

## Memakai data lama
Sebelum `php spark migrate`, salin `../backend/contacts.db` ke `writable/contacts.db`.

## Memakai MySQL (XAMPP)
Buat database kosong `kontak`, salin file `env` menjadi `.env`, tambahkan:

    database.default.DBDriver = MySQLi
    database.default.hostname = localhost
    database.default.database = kontak
    database.default.username = root
    database.default.password =
    database.default.port = 3306

Lalu jalankan `php spark migrate`.

## Endpoint
| Method | URL | Fungsi |
|---|---|---|
| GET | /api/contacts?search=&page=&limit= | daftar kontak |
| GET | /api/contacts/check?phone=&email= | cek duplikat |
| GET | /api/contacts/{id} | detail |
| POST | /api/contacts | tambah |
| PUT | /api/contacts/{id} | ubah |
| DELETE | /api/contacts/{id} | hapus |
