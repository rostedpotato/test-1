# PARKEE Technical Test - Panduan Menjalankan Script Linux

Folder ini berisi jawaban untuk 18 soal Linux pada technical test PARKEE. Soal nomor 12 memiliki dua implementasi, sehingga jumlah file shell script adalah 19.

Semua script yang membutuhkan nilai masukan dapat dijalankan **tanpa parameter**. Setelah command dipanggil, script akan meminta nilai yang dibutuhkan satu per satu. Parameter command line lama tetap didukung untuk keperluan otomatisasi.

Contoh alur input nomor 1:

```text
$ ./01_find_by_extension.sh
Directory: /var/log
Extension (for example txt): log
```

Dengan pola yang sama, script lain akan meminta `source directory`, `backup directory`, nama service, username, alamat server, atau nilai lain yang diperlukan setelah command dijalankan.

## 1. Persiapan lingkungan

Jalankan script ini di Linux (disarankan Ubuntu/Debian pada VM atau server uji), **bukan** di Command Prompt atau PowerShell Windows. Jika memakai WSL, buka terminal distro Linux lalu masuk ke folder project, misalnya:

```bash
cd /mnt/c/Users/arnol/Documents/Codex/2026-08-04/ini/outputs/linux
```

Beri izin eksekusi kepada seluruh script:

```bash
chmod +x *.sh
```

Periksa Bash terlebih dahulu:

```bash
bash --version
```

Untuk sebagian besar soal, Ubuntu biasanya sudah memiliki tool yang dibutuhkan. Bila belum tersedia, instal kebutuhan dasar berikut:

```bash
sudo apt update
sudo apt install -y openssh-client rsync curl iptables netplan.io python3
```

> Peringatan: nomor 5, 11, 13, 17, dan 18 dapat mengubah sistem. Nomor 17 (firewall) dan 18 (Netplan) sebaiknya diuji dari console VM atau server uji, bukan melalui SSH, karena koneksi aktif dapat terganggu.

## 2. Menjalankan soal 1-10

| No. | Script | Contoh menjalankan |
|---:|---|---|
| 1 | `01_find_by_extension.sh` | `./01_find_by_extension.sh` |
| 2 | `02_backup_and_compress.sh` | `./02_backup_and_compress.sh` |
| 3 | `03_file_statistics.sh` | `./03_file_statistics.sh` |
| 4 | `04_backup_with_rotation.sh` | `./04_backup_with_rotation.sh` |
| 5 | `05_update_system_packages.sh` | `LOG_FILE="$HOME/system-update.log" ./05_update_system_packages.sh` |
| 6 | `06_generate_ssh_key.sh` | `./06_generate_ssh_key.sh` |
| 7 | `07_copy_public_key_remote.sh` | `./07_copy_public_key_remote.sh` |
| 8 | `08_check_ssh_connection.sh` | `./08_check_ssh_connection.sh` |
| 9 | `09_add_ssh_key_to_authorized_keys.sh` | `sudo ./09_add_ssh_key_to_authorized_keys.sh` |
| 10 | `10_remove_ssh_key_from_authorized_keys.sh` | `sudo ./10_remove_ssh_key_from_authorized_keys.sh` |

Catatan nomor 1-10:

- Nomor 1 menerima ekstensi dengan atau tanpa titik, misalnya `txt` atau `.txt`.
- Lokasi backup pada nomor 2 dan 4 tidak boleh berada di dalam direktori sumber.
- Nomor 4 hanya menghapus arsip backup dengan nama yang dibuat oleh script tersebut dan yang lebih lama dari 7 hari.
- Nomor 5 mengenali `apt`, `dnf`, `yum`, `pacman`, dan `zypper`. Gunakan VM karena proses pembaruan package dapat mengubah sistem.
- Nomor 6 menghasilkan key ED25519. Nama direktori dan nama key diminta melalui prompt; passphrase default kosong agar proses pembuatan key tidak berhenti meminta input tambahan. Untuk penggunaan sungguhan, gunakan passphrase dan jangan menyimpan private key di repository.
- Nomor 7 dapat meminta password remote sekali saat memasang public key. Setelah itu, nomor 8 memeriksa koneksi SSH tanpa password (`BatchMode=yes`).
- Nomor 9 tidak menambahkan key yang identik dua kali. Nomor 10 membuat backup `authorized_keys` sebelum menghapus seluruh baris yang mengandung string unik yang diberikan.

## 3. Menjalankan soal 11-18

| No. | Script | Contoh menjalankan |
|---:|---|---|
| 11 | `11_manage_service.sh` | `sudo ./11_manage_service.sh` |
| 12a | `12_copy_with_scp.sh` | `./12_copy_with_scp.sh` |
| 12b | `12_copy_with_rsync.sh` | `./12_copy_with_rsync.sh` |
| 13 | `13_create_python_systemd_service.sh` | `sudo ./13_create_python_systemd_service.sh` |
| 14 | `14_monitor_cpu.sh` | `./14_monitor_cpu.sh` |
| 15 | `15_monitor_disk_with_webhook.sh` | `./15_monitor_disk_with_webhook.sh` |
| 16 | `16_show_system_information.sh` | `./16_show_system_information.sh` |
| 17 | `17_configure_iptables_firewall.sh` | `sudo ./17_configure_iptables_firewall.sh --dry-run` |
| 18 | `18_configure_netplan.sh` | `sudo ./18_configure_netplan.sh --try` |

Catatan nomor 11-18:

- Nomor 11 membutuhkan sistem berbasis `systemd`. Contoh service yang umum: `nginx`, `ssh`, atau `cron`.
- Nomor 12 mendukung file maupun direktori. SCP melakukan transfer biasa; rsync menggunakan `-avz` dan lebih cocok untuk sinkronisasi berulang.
- Nomor 13 membuat program Python heartbeat dan unit file `/etc/systemd/system/parkee-heartbeat.service`, lalu menjalankannya. Periksa dengan:

  ```bash
  sudo systemctl status parkee-heartbeat
  sudo journalctl -u parkee-heartbeat -f
  ```

  Hentikan dan hapus setelah demo bila tidak lagi diperlukan:

  ```bash
  sudo systemctl disable --now parkee-heartbeat
  sudo rm /etc/systemd/system/parkee-heartbeat.service
  sudo systemctl daemon-reload
  ```

- Nomor 14 mengambil dua snapshot `/proc/stat` dengan jarak 60 detik. Ketika CPU lebih dari 75%, hasil ditulis ke log. Tambahkan `--once` untuk satu kali pengukuran.
- Nomor 15 menggunakan webhook yang kompatibel dengan Slack. Jangan masukkan URL webhook asli ke repository GitHub.
- Nomor 16 tidak membutuhkan akses root.
- Nomor 17 mengatur firewall IPv4: semua koneksi keluar diizinkan; koneksi masuk hanya untuk port 22, 80, dan 443; sisanya ditolak. Jalankan `--dry-run` dulu. Saat diterapkan, aturan lama dibackup di `/root/iptables.backup.<timestamp>`.
- Nomor 18 hanya berjalan bila interface bernama `eth0` dan Netplan terpasang. Opsi `--try` memberi kesempatan membatalkan konfigurasi bila koneksi putus. Script menulis `/etc/netplan/99-parkee-static-eth0.yaml` dengan IP `192.168.1.100/24`, gateway `192.168.1.1`, serta DNS Google.

## 4. Validasi sebelum dikirim

Lakukan pemeriksaan sintaks semua script:

```bash
for script in *.sh; do
  bash -n "$script" || exit 1
done
echo "Semua script lolos pemeriksaan sintaks."
```

Jika `shellcheck` tersedia, lakukan pemeriksaan tambahan:

```bash
shellcheck *.sh
```

Untuk pengiriman technical test, sertakan folder ini di repository GitHub dan pastikan README utama repository menautkan ke panduan ini.
