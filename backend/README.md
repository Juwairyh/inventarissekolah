# Backend Kontak Supplier Sekolah (CodeIgniter 4)

REST API untuk aplikasi Flutter "Kontak Supplier Sekolah" (scan kartu nama dan
CRUD kontak supplier). Backend ini menggantikan backend Express yang lama.

## Kebutuhan
- PHP 8.2 atau lebih baru, dengan ekstensi `intl`, `mbstring`, dan `mysqli`
- Composer
- MySQL (misalnya dari XAMPP)

## Menjalankan
1. Nyalakan MySQL di XAMPP.
2. Buat database kosong bernama `inventarissekolah`.
3. Jalankan perintah berikut dari folder `backend`:

       composer install
       php spark migrate
       php spark serve --host 0.0.0.0 --port 3000

4. Tes di browser: http://localhost:3000/api/contacts
   Jika berhasil, muncul JSON berisi `"data":[]`.

Pengaturan database bawaan ada di `app/Config/Database.php`:
MySQLi, host `localhost`, user `root`, tanpa password, database
`inventarissekolah`, port 3306. Jika berbeda, salin file `env` menjadi `.env`
lalu ubah nilainya, contoh:

    database.default.hostname = localhost
    database.default.database = inventarissekolah
    database.default.username = root
    database.default.password =
    database.default.port = 3306

## Menghubungkan dengan aplikasi
HP dan laptop harus berada di Wi-Fi yang sama. Cari IP laptop dengan
`ipconfig`, lalu isi di aplikasi (ikon gerigi), contoh `http://192.168.1.8:3000`.
Untuk emulator Android gunakan `http://10.0.2.2:3000`.

## Endpoint
| Method | URL | Fungsi |
|---|---|---|
| GET | /api/contacts?search=&page=&limit= | daftar dan pencarian kontak |
| GET | /api/contacts/check?phone=&email= | cek duplikat |
| GET | /api/contacts/{id} | detail |
| POST | /api/contacts | tambah |
| PUT | /api/contacts/{id} | ubah |
| DELETE | /api/contacts/{id} | hapus |

## Validasi di server
- Nama wajib diisi.
- Email (jika diisi) harus berformat valid.

## Catatan
Belum ada autentikasi dan komunikasi masih HTTP, jadi cocok untuk pengembangan
dan demo, belum untuk produksi.