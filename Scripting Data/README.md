# PARKEE Technical Test - Scripting Data dengan Python/Pandas

Bagian ini menggabungkan data transaksi dari tiga cabang toko, membersihkan data, menghapus duplikat, lalu menghitung total penjualan per cabang.

## Isi folder

```text
pandas/
  branch_a.csv
  branch_b.csv
  branch_c.csv
  process_sales.py
  combined_transactions.csv
  total_sales_per_branch.csv
  README.md
```

## Persiapan Python

Pastikan Python 3.9 atau lebih baru sudah terpasang. Dari folder `pandas`, instal pandas:

```powershell
python -m pip install pandas
```

Pada Linux/macOS, command yang sama dapat dijalankan dengan `python3`:

```bash
python3 -m pip install pandas
```

Opsional, gunakan virtual environment agar dependency project terisolasi:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install pandas
```

## Menjalankan script

Pastikan terminal berada di folder yang berisi `process_sales.py` dan ketiga file input CSV, lalu jalankan:

```powershell
python process_sales.py
```

Script akan:

1. Membaca `branch_a.csv`, `branch_b.csv`, dan `branch_c.csv`.
2. Menggabungkan ketiganya menjadi satu DataFrame.
3. Menghapus baris yang kosong pada `transaction_id`, `date`, atau `customer_id`.
4. Mengubah `date` menjadi tipe datetime.
5. Menghapus duplikat berdasarkan `transaction_id` dan menyimpan tanggal terbaru.
6. Menghasilkan `combined_transactions.csv` yang sudah dibersihkan.
7. Menghitung `quantity * price` dan total penjualan per `branch`.
8. Menghasilkan `total_sales_per_branch.csv`.

## File output

`combined_transactions.csv` berisi data transaksi gabungan yang sudah dibersihkan. Dengan data contoh pada soal, jumlahnya menjadi 15 baris karena dua baris memiliki nilai wajib kosong dan satu transaksi duplikat dihapus.

`total_sales_per_branch.csv` berisi dua kolom berikut:

```text
branch,total
A,265.0
B,380.0
C,480.0
```

Transaksi `transaction_id=14` muncul dua kali pada `branch_c.csv`. Script mempertahankan data tanggal terbaru, yaitu `2023-01-03`.

## Opsi command line

Gunakan `--input-dir` jika file input berada di folder lain:

```powershell
python process_sales.py --input-dir .\data
```

Gunakan `--combined-output` dan `--output` untuk menentukan nama file hasil:

```powershell
python process_sales.py `
  --combined-output .\hasil\combined_clean.csv `
  --output .\hasil\sales_per_branch.csv
```

Jika muncul `PermissionError`, tutup file CSV yang sedang terbuka di Excel atau aplikasi lain, kemudian jalankan ulang script. Alternatifnya, gunakan nama output baru.

## Validasi sebelum dikirim

Periksa sintaks script:

```powershell
python -m py_compile process_sales.py
```

Jalankan script dan pastikan output menunjukkan:

```text
Rows before cleaning : 18
Rows after cleaning  : 15
```

Jangan mengubah nama kolom input karena script memvalidasi kolom berikut:

`transaction_id`, `branch`, `date`, `product_id`, `quantity`, `price`, `customer_id`.
