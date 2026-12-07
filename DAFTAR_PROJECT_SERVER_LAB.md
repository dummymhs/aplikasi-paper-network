# Daftar Project yang Akan Di-deploy ke Server LAB

Nama          : ................................
NIM           : 230411100060
Mata kuliah   : Pencarian dan Penambangan Web
Tanggal target: Kamis, 10 Desember 2026

## Aturan port

Port sisi kiri (host) dibedakan untuk setiap mahasiswa, mulai dari 9001.
Port sisi kanan (container) tetap 8501 karena itu port Streamlit di dalam
image. Jadi mahasiswa pertama memakai 9001, kedua 9002, dan seterusnya.

| No | Nama Project | Repository | Port Host | Port Container | Status |
|----|--------------|------------|-----------|----------------|--------|
| 1  | Aplikasi Paper Network (SLR) | https://github.com/dummymhs/aplikasi-paper-network | 9001 | 8501 | Siap deploy |

Project lain tinggal ditambahkan di bawahnya dengan port 9002, 9003, dan
seterusnya. Setiap project memakai folder sendiri dan `docker-compose.yml`
sendiri supaya tidak saling bentrok.

## Cara deploy di server

```bash
git clone https://github.com/dummymhs/aplikasi-paper-network.git
cd aplikasi-paper-network
docker compose up -d --build
```

Akses dari browser: `http://IP_SERVER:9001`

Perintah perawatan:

```bash
docker compose ps
docker compose logs -f
docker compose down
```

Kalau nomor port yang diberikan bukan 9001, cukup ubah angka di sisi kiri
pada bagian `ports` di `docker-compose.yml`, lalu jalankan ulang
`docker compose up -d`.
