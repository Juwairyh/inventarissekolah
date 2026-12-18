@echo off
REM Jalankan setelah MySQL di XAMPP berstatus hijau (Start).
cd /d "%~dp0"
echo === Membuat tabel database (migrate) ===
php spark migrate
echo.
echo === Menjalankan server di port 3000 ===
echo Alamat untuk aplikasi: http://IP-LAPTOP:3000
php spark serve --host 0.0.0.0 --port 3000
pause
