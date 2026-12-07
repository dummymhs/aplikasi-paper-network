# Daftar Project yang Akan Di-deploy ke Server LAB

Nama          : ................................
NIM           : 230411100060
Mata kuliah   : Pencarian dan Penambangan Web
Tanggal target: Kamis, 10 Desember 2026

## Aturan port

Port sisi kiri (host) dibedakan untuk setiap mahasiswa, mulai dari 9001.
Port sisi kanan (container) tetap 8501 karena itu port Streamlit di dalam
image. Project ini mendapat port host 9005.

| No | Nama Project | Repository | Port Host | Port Container | Status |
|----|--------------|------------|-----------|----------------|--------|
| 1  | Aplikasi Paper Network (SLR) | https://github.com/dummymhs/aplikasi-paper-network | 9005 | 8501 | Siap deploy |

Project lain ditambahkan di bawahnya dengan port 9001, 9002, dan seterusnya
sesuai pembagian. Setiap project memakai folder sendiri dan
`docker-compose.yml` sendiri supaya tidak saling bentrok.

## Cara deploy di server

```bash
git clone https://github.com/dummymhs/aplikasi-paper-network.git
cd aplikasi-paper-network
docker compose up -d --build
```

Akses dari browser: `http://IP_SERVER:9005`

Perintah perawatan:

```bash
docker compose ps
docker compose logs -f
docker compose down
```

Nomor port pada `docker-compose.yml` sudah diset 9005. Jika pembagian dari
laboratorium berubah, angka di sisi kiri bagian `ports` disesuaikan lalu
container dijalankan ulang dengan `docker compose up -d`.
