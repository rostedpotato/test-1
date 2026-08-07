# Linux 
PARKEE Technical Test - Linux Operations Shell ScriptsDokumen ini berisi panduan lengkap persiapan, instalasi dependensi, serta petunjuk penggunaan untuk 18 skrip otomatisasi Linux dalam rangka Technical Test PARKEE untuk posisi Software Engineer (Ops).Seluruh skrip dalam repositori ini telah dirancang dengan standar production-ready (set -euo pipefail) dan mendukung 2 mode eksekusi:CLI Arguments (Parameter Langsung): Cocok untuk kebutuhan otomasi skrip atau integrasi pipa CI/CD.Mode Interaktif (Prompt Input): Dijalankan tanpa argumen, skrip akan meminta masukan data secara bertahap.1. Persiapan Lingkungan (General Setup)Pastikan Anda menjalankan skrip-skrip ini pada lingkungan sistem operasi berbasis Linux (seperti Ubuntu, Debian, RHEL, AlmaLinux, atau WSL2 di Windows).A. Memberikan Izin Eksekusi (Executable Permission)Sebelum menjalankan skrip untuk pertama kali, berikan izin eksekusi pada seluruh berkas .sh melalui terminal:chmod +x *.sh
B. Verifikasi Versi ShellSeluruh skrip membutuhkan interpretator Bash modern (minimal Bash v4.0). Periksa versi Bash Anda dengan perintah:bash --version
2. Dependensi Sistem (Prerequisites & Packages)Sebagian besar skrip memanfaatkan utilitas bawaan Linux. Namun, untuk memastikan seluruh skrip berjalan tanpa kendala, pasang paket-paket pendukung berikut sesuai distribusi Linux yang Anda gunakan:A. Untuk Distribusi Ubuntu / Debian:sudo apt update
sudo apt install -y openssh-client rsync python3 curl iptables netplan.io tar coreutils grep gawk systemd
B. Untuk Distribusi RHEL / AlmaLinux / CentOS:sudo dnf install -y openssh-clients rsync python3 curl iptables tar coreutils grep gawk systemd epel-release
sudo dnf install -y netplan # (opsional, jika menguji Netplan di RHEL)
Ringkasan Dependensi per Soal:Soal 01 – 04 (Manajemen File & Backup): find, sort, tar, wc, grep, realpath, basenameSoal 05 (Pembaruan Paket Sistem): Package manager lokal (apt-get, dnf, yum, pacman, atau zypper), sudo, teeSoal 06 – 08 (SSH Key & Remote Checking): openssh-client (ssh-keygen, ssh-copy-id, ssh)Soal 09 – 10 (Pengelolaan authorized_keys): install, getent, awk, mktemp, sudoSoal 11 & 13 (Pengelolaan Service & Systemd): systemctl, systemd, python3, sudoSoal 12a & 12b (Transfer Berkas SCP & Rsync): rsync, scp (openssh-client)Soal 14 & 16 (Monitoring CPU & Informasi Sistem): awk, /proc/stat, who, date, hostnameSoal 15 (Monitoring Disk & Discord Webhook): df, curl, awkSoal 17 (Pengaturan Firewall IPTables): iptables, iptables-save, systemctlSoal 18 (Konfigurasi Jaringan Netplan): netplan, ip3. Panduan Eksekusi Skrip (Soal 01 - 10)Soal 01: Pencarian File Berdasarkan Ekstensi (01_find_by_extension.sh)Mencari seluruh file dengan ekstensi tertentu di dalam sebuah direktori secara rekursif.Cara 1 (Parameter / CLI):./01_find_by_extension.sh /var/log log
Cara 2 (Interaktif):./01_find_by_extension.sh
Prompt input:Directory: /var/log
Extension (for example txt): log
Soal 02: Backup dan Kompresi File (02_backup_and_compress.sh)Mengompresi direktori sumber menjadi arsip .tar.gz yang dilengkapi stempel waktu (timestamp).Cara 1 (Parameter / CLI):./02_backup_and_compress.sh /srv/app /var/backups
Cara 2 (Interaktif):./02_backup_and_compress.sh
Prompt input:Source directory: /srv/app
Backup directory: /var/backups
Soal 03: Menghitung Statistik File (03_file_statistics.sh)Menghitung dan menampilkan jumlah baris, kata, serta karakter dari seluruh file teks dalam format tabel yang rapi.Cara 1 (Parameter / CLI):./03_file_statistics.sh ./documents
Cara 2 (Interaktif):./03_file_statistics.sh
Prompt input:Directory: ./documents
Soal 04: Backup Direktori dan Rotasi Log (04_backup_with_rotation.sh)Melakukan backup direktori dan secara otomatis menghapus berkas backup lama yang usianya melebihi 7 hari.Cara 1 (Parameter / CLI):./04_backup_with_rotation.sh /srv/app /var/backups
Cara 2 (Interaktif):./04_backup_with_rotation.sh
Prompt input:Source directory: /srv/app
Backup directory: /var/backups
Soal 05: Automasi Pembaharuan Sistem (05_update_system_packages.sh)Mendeteksi package manager OS secara otomatis dan mencatat seluruh proses pembaruan ke dalam berkas log.Cara 1 (Otomatis dengan Privilege Sudo):sudo ./05_update_system_packages.sh
Cara 2 (Menentukan Path File Log Kustom):LOG_FILE="/var/log/my_system_update.log" sudo -E ./05_update_system_packages.sh
Soal 06: Membuat dan Menyimpan SSH Key (06_generate_ssh_key.sh)Membuat pasangan SSH Key (ED25519) dan menyimpannya di direktori yang ditentukan.Cara 1 (Parameter / CLI):./06_generate_ssh_key.sh ~/.ssh id_ed25519_parkee
Cara 2 (Interaktif):./06_generate_ssh_key.sh
Prompt input:Output directory (for example /home/user/.ssh): ~/.ssh
Key name [id_ed25519]: id_ed25519_parkee
Soal 07: Mengcopy Public Key ke Server Remote (07_copy_public_key_remote.sh)Menyalin kunci publik ke server remote untuk memungkinkan login SSH tanpa kata sandi.Cara 1 (Parameter / CLI):./07_copy_public_key_remote.sh ~/.ssh/id_ed25519.pub deploy 192.168.1.50
Cara 2 (Interaktif):./07_copy_public_key_remote.sh
Prompt input:Public key file: /root/.ssh/id_ed25519.pub
Remote username: deploy
Remote server IP/hostname: 192.168.1.50
Soal 08: Mengecek Koneksi SSH ke Server Remote (08_check_ssh_connection.sh)Menguji koneksi SSH non-interactive (tanpa password) ke server remote dan menampilkan status berhasil atau gagal.Cara 1 (Parameter / CLI):./08_check_ssh_connection.sh deploy 192.168.1.50
Cara 2 (Interaktif):./08_check_ssh_connection.sh
Prompt input:Remote username: deploy
Remote server IP/hostname: 192.168.1.50
Soal 09: Menambahkan SSH Key ke authorized_keys (09_add_ssh_key_to_authorized_keys.sh)Menambahkan kunci publik ke file ~/.ssh/authorized_keys milik user lokal tanpa membuat baris duplikat.Cara 1 (Parameter / CLI):sudo ./09_add_ssh_key_to_authorized_keys.sh ./id_ed25519.pub deploy
Cara 2 (Interaktif):sudo ./09_add_ssh_key_to_authorized_keys.sh
Prompt input:Public key file: ./id_ed25519.pub
Local username: deploy
Soal 10: Menghapus SSH Key dari authorized_keys (10_remove_ssh_key_from_authorized_keys.sh)Menghapus kunci publik dari berkas ~/.ssh/authorized_keys milik user lokal berdasarkan kata kunci/string unik.Cara 1 (Parameter / CLI):sudo ./10_remove_ssh_key_from_authorized_keys.sh "id_ed25519_parkee" deploy
Cara 2 (Interaktif):sudo ./10_remove_ssh_key_from_authorized_keys.sh
Prompt input:Unique string from the public key: id_ed25519_parkee
Local username: deploy
4. Panduan Eksekusi Skrip (Soal 11 - 18)Soal 11: Pengelolaan Service (11_manage_service.sh)Menjalankan (start), menghentikan (stop), atau memeriksa status (status) dari suatu systemd service.Cara 1 (Parameter / CLI):sudo ./11_manage_service.sh status nginx
Cara 2 (Interaktif):sudo ./11_manage_service.sh
Prompt input:Action (start, stop, status): status
Service name: nginx
Soal 12a: Transfer Berkas via Rsync (12_copy_with_rsync.sh)Menyalin berkas atau direktori ke folder home milik user di server remote menggunakan rsync.Cara 1 (Parameter / CLI):./12_copy_with_rsync.sh ./app.tar.gz deploy 192.168.1.50
Cara 2 (Interaktif):./12_copy_with_rsync.sh
Prompt input:Source file/directory: ./app.tar.gz
Remote username: deploy
Remote server IP/hostname: 192.168.1.50
Soal 12b: Transfer Berkas via SCP (12_copy_with_scp.sh)Menyalin berkas atau direktori ke folder home milik user di server remote menggunakan scp.Cara 1 (Parameter / CLI):./12_copy_with_scp.sh ./my_folder deploy 192.168.1.50
Cara 2 (Interaktif):./12_copy_with_scp.sh
Prompt input:Source file/directory: ./my_folder
Remote username: deploy
Remote server IP/hostname: 192.168.1.50
Soal 13: Membuat Unit File Systemd untuk Python Service (13_create_python_systemd_service.sh)Membuat script Python sederhana (heartbeat), mendaftarkan berkas .service ke /etc/systemd/system/, lalu menjalankannya secara otomatis.Cara 1 (Parameter / CLI):sudo ./13_create_python_systemd_service.sh parkee-heartbeat /opt/parkee-heartbeat deploy
Cara 2 (Interaktif / Default Prompt):sudo ./13_create_python_systemd_service.sh
Prompt input (tekan Enter untuk memakai nilai default):Service name [parkee-heartbeat]: 
Install directory [/opt/parkee-heartbeat]: 
Run service as user [deploy]: 
Verifikasi & Pembersihan Service:# Memeriksa status service yang telah dibuat
sudo systemctl status parkee-heartbeat

# Menghentikan & menghapus service jika sudah selesai diuji
sudo systemctl disable --now parkee-heartbeat
sudo rm /etc/systemd/system/parkee-heartbeat.service
sudo systemctl daemon-reload
Soal 14: Monitoring Penggunaan CPU (14_monitor_cpu.sh)Memantau rata-rata penggunaan CPU setiap 1 menit dari /proc/stat. Jika penggunaan CPU melampaui 75%, catatan akan ditulis ke dalam berkas log.Cara 1 (Monitoring Berkelanjutan):./14_monitor_cpu.sh /var/log/cpu_monitor.log
Cara 2 (Pengujian Satu Kali / --once):./14_monitor_cpu.sh --once
Soal 15: Monitoring Penggunaan Disk dengan Discord Webhook (15_monitor_disk_with_webhook.sh)Melakukan pengecekan penggunaan disk secara berkala (default: setiap 10 menit/600 detik). Jika penggunaan disk melebihi batas threshold, peringatan akan dikirimkan ke Discord via Webhook.Cara 1 (Parameter CLI + Environment Variable):WEBHOOK_URL="https://discord.com/api/webhooks/YOUR_WEBHOOK_URL" ./15_monitor_disk_with_webhook.sh 80 600
Cara 2 (Interaktif):./15_monitor_disk_with_webhook.sh
Prompt input:Disk threshold percentage [80]: 80
Discord webhook URL: https://discord.com/api/webhooks/YOUR_WEBHOOK_URL
Soal 16: Menampilkan Informasi Sistem (16_show_system_information.sh)Menampilkan informasi dasar sistem: nama host, waktu sistem terkini, serta jumlah user unik yang sedang login.Eksekusi:./16_show_system_information.sh
Contoh Output:Hostname        : reverse-proxy
Current time    : 2026-08-07T15:22:58+07:00
Logged-in users : 2
Soal 17: Pengaturan Firewall dengan iptables (17_configure_iptables_firewall.sh)Mengonfigurasi aturan iptables: mengizinkan trafik keluar, membuka port masuk 22 (SSH), 80 (HTTP), dan 443 (HTTPS), serta menolak (REJECT) seluruh port masuk lainnya. Script ini secara otomatis mencegah bentrokan dengan firewalld.Cara 1 (Simulasi / Dry Run):sudo ./17_configure_iptables_firewall.sh --dry-run
Cara 2 (Eksekusi Penerapan Firewall Langsung):sudo ./17_configure_iptables_firewall.sh
Soal 18: Konfigurasi Jaringan dengan netplan (18_configure_netplan.sh)Mengonfigurasi antarmuka eth0 menggunakan Netplan dengan IP Statis 192.168.1.100/24, Gateway 192.168.1.1, dan DNS Google (8.8.8.8, 8.8.4.4).Cara 1 (Pengujian Aman / Auto-Rollback jika Terputus):sudo ./18_configure_netplan.sh --try
Cara 2 (Penerapan Langsung):sudo ./18_configure_netplan.sh
5. Validasi Sintaks Sebelum PengirimanSebelum mengunggah atau menyerahkan berkas skrip, Anda dapat menjalankan perintah looping berikut untuk menguji kelayakan sintaks seluruh skrip .sh:for script in *.sh; do
  bash -n "$script" || exit 1
done
echo "Seluruh skrip lolos verifikasi sintaks Bash."
Bila perangkat lunak shellcheck tersedia di sistem Anda, lakukan analisis statis tambahan:shellcheck *.sh
