# PARKEE Technical Test - API Universities

Script ini mengambil data universitas dari Hipolabs Universities API berdasarkan kata kunci negara, lalu menampilkan dan menyimpan tabel dengan lima kolom yang diminta pada soal.

## Isi folder

```text
api/
  universities_api.py
  requirements.txt
  README.md
```

## Persiapan Python

Pastikan Python 3.9 atau lebih baru sudah terpasang. Dari folder `api`, instal dependency:

```powershell
python -m pip install -r requirements.txt
```

Dependency yang digunakan hanya `pandas`. Koneksi HTTP memakai library bawaan Python `urllib`, sehingga tidak memerlukan `requests`.

## Menjalankan script

Jalankan dengan kata kunci negara sebagai parameter:

```powershell
python universities_api.py "United States"
```

Script menggunakan endpoint:

```text
http://universities.hipolabs.com/search
```

Parameter `country` dikirim secara aman melalui query parameter. Secara default, script memilih data yang tidak memiliki nilai `state-province`, sesuai permintaan soal.

## Pilihan filter state-province

Tampilkan data tanpa state/province:

```powershell
python universities_api.py "United States" --state-province missing
```

Tampilkan data yang memiliki state/province:

```powershell
python universities_api.py "United States" --state-province present
```

Nonaktifkan filter:

```powershell
python universities_api.py "United States" --state-province all
```

## Kolom tabel

Output hanya menggunakan lima kolom berikut:

| Kolom | Sumber API | Keterangan |
|---|---|---|
| Name | `name` | Nama universitas |
| Web pages | `web_pages` | URL website universitas |
| Country | `country` | Negara |
| Domains | `domains` | Domain universitas |
| State Province | `state-province` | Provinsi/state; dapat kosong |

Nilai `web_pages` dan `domains` yang berbentuk list JSON diubah menjadi teks yang dipisahkan koma agar mudah dibaca di terminal dan CSV.

## Tampilan terminal dan output CSV

Tabel terminal menggunakan format ASCII dengan batas kolom dan pemenggalan otomatis untuk URL panjang, sehingga tetap terbaca di Windows CMD maupun PowerShell.

Secara default, maksimal 20 baris ditampilkan di terminal, tetapi CSV tetap berisi seluruh hasil. Untuk menampilkan semua baris:

```powershell
python universities_api.py "United States" --max-display 0
```

Nama output dibuat otomatis, misalnya:

```text
universities_united_states_missing.csv
```

Tentukan lokasi output sendiri dengan `--output`:

```powershell
python universities_api.py "United States" `
  --state-province present `
  --output .\hasil\universities_us.csv
```

## Alur proses

1. Menerima kata kunci `country` dari command line.
2. Mengirim request ke API dengan parameter `country`.
3. Membaca response JSON.
4. Memilih lima kolom yang dibutuhkan.
5. Memfilter nilai `state-province` sesuai opsi.
6. Mengubah list URL/domain menjadi teks.
7. Menampilkan tabel rapi di terminal.
8. Menyimpan hasil lengkap ke CSV.

## Validasi sebelum dikirim

Periksa sintaks script:

```powershell
python -m py_compile universities_api.py
```

Pastikan koneksi internet tersedia saat menjalankan script. Jika muncul error koneksi atau `HTTP`, periksa koneksi jaringan dan akses endpoint API. Jika CSV output sedang terbuka di Excel, tutup terlebih dahulu agar file dapat ditulis ulang.
