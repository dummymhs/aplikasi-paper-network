# Laporan Proyek Aplikasi Jaringan Paper SLR

Mata kuliah: Pencarian dan Penambangan Web
NIM: 230411100060

## 1. Ringkasan

Aplikasi ini dipakai untuk memetakan literatur tentang sistem informasi gudang
label. Topiknya mencakup pencatatan stok, pengukuran berat, diameter, dan
panjang, penetapan harga, serta perencanaan kebutuhan produksi.

Paper dikumpulkan dari Scopus dan Web of Science. Metadata dan daftar referensi
diambil dari OpenAlex, dengan Crossref sebagai cadangan. Dari 115 baris unik,
113 paper punya DOI dan diproses. Hasilnya empat jaringan: sitasi, ko-sitasi,
penulis, dan kata kunci. PageRank dihitung dengan alpha 0,85.

Jaringan sitasi didominasi referensi di luar kumpulan paper seed. Ko-sitasi
lebih membantu untuk melihat rujukan yang dipakai bersama, sedangkan kata kunci
menunjukkan topik yang paling sering muncul: inventory management, safety stock,
dan demand forecasting. Aplikasi Streamlit disiapkan untuk server kampus di
port 9006.

## 2. Latar Belakang dan Tujuan

Pemetaan literatur tidak cukup dari satu paper. Daftar referensi bisa
menunjukkan paper mana yang jadi rujukan bersama, tema apa yang mengelompok,
siapa penulis yang aktif, dan kata kunci apa yang sering dipakai.

Tujuan proyek:

1. Membuat pipeline pengambilan dan pembersihan metadata yang bisa dijalankan
   ulang.
2. Membangun jaringan sitasi dan ko-sitasi dari daftar referensi paper seed.
3. Membangun jaringan penulis dan kata kunci dari metadata yang sama.
4. Menyediakan aplikasi visual untuk eksplorasi data.
5. Menyiapkan paket deployment untuk server kampus.

## 3. Batasan

- Data yang dipakai terbit 2021 sampai 2026. Sebagian paper bertanggal 2021
  karena tahun terbit daring berbeda dari tahun cetak.
- Paper seed berasal dari Scopus dan Web of Science. Setelah deduplikasi ada
  115 baris unik, 113 di antaranya punya DOI.
- Metadata diambil dari OpenAlex. Crossref hanya dipakai kalau OpenAlex tidak
  punya paper atau daftar referensinya.
- Analisis memakai metadata dan daftar referensi, bukan isi penuh PDF. Sebagian
  besar PDF berbayar.
- Ada empat jaringan. Bibliographic coupling belum dibuat.

## 4. Metode

Pipeline dibagi empat tahap. Perintah dan hasilnya disimpan di repo supaya bisa
diulang.

### 4.1 Pengambilan metadata

DOI seed diambil satu per satu dari OpenAlex. Respons mentah disimpan di
`data/raw/papers/`, satu file JSON per paper. Detail referensi disimpan di
`data/raw/referensi_detail.json` supaya tahap berikutnya tidak mengunduh ulang.

### 4.2 Pembersihan dan relasi

DOI, judul, tahun, penulis, dan kata kunci dinormalisasi. Referensi tiap paper
dicocokkan ke paper seed lain atau ke referensi lain lewat DOI atau ID OpenAlex.
Output tahap ini adalah `paper_master.csv`, `relasi_referensi.csv`,
`relasi_penulis.csv`, `relasi_kata_kunci.csv`, dan `tanpa_referensi.csv`.

### 4.3 Jaringan sitasi dan ko-sitasi

Jaringan sitasi berupa graf berarah dari paper pengutip ke paper yang dikutip.
PageRank dihitung pada graf penuh dengan alpha 0,85.

Jaringan ko-sitasi berupa graf tak berarah antara dua referensi yang dikutip
bersama oleh paper seed. Bobot busur adalah jumlah paper seed yang mengutip
pasangan itu. Pasangan dengan bobot satu dibuang supaya graf tidak terlalu
padat.

### 4.4 Jaringan penulis dan kata kunci

Dua penulis dihubungkan kalau pernah menulis bersama. Bobot busur adalah jumlah
paper yang mereka tulis bersama.

Dua kata kunci dihubungkan kalau muncul di paper yang sama. Bobot busur adalah
jumlah paper tempat keduanya muncul.

### 4.5 Perangkat

Python 3.12, pandas, NetworkX, pyvis, Streamlit, dan Docker.

## 5. Hasil

### 5.1 Dataset dan metadata

- Paper seed yang diproses: 113 paper dengan DOI unik.
- Komposisi sumber awal: 93 paper hanya Scopus, 12 paper ada di Scopus dan WoS,
  8 paper hanya WoS.
- Metadata ditemukan di OpenAlex: 112 paper. Satu paper tidak ditemukan.
- Paper yang punya daftar referensi: 104 dari 113, atau 92 persen.
- Paper tanpa daftar referensi: 9 paper, dicatat di `tanpa_referensi.csv`.
- Referensi mentah: 3.513. Setelah deduplikasi menjadi 3.355 referensi unik,
  3.331 di antaranya punya judul atau DOI.
- Rata-rata referensi per paper: 31,1. Median 25. Terbanyak pada satu paper:
  140.
- Semua 113 paper punya data penulis, 112 punya kata kunci.
- Abstrak tersedia untuk 80 paper, 41 paper berstatus akses terbuka.

### 5.2 Jaringan sitasi

- Simpul: 3.466.
- Busur: 3.513.
- Density: 0,000293.
- Rata-rata derajat: 2,03.
- Paper seed: 113. Paper referensi: 3.353.
- Busur yang menghubungkan sesama paper seed: 2.

Hampir semua busur mengarah ke referensi di luar kumpulan seed. Kueri masih
lebar, jadi 113 paper tersebar di beberapa submasalah dan jarang saling
mengutip.

### 5.3 Jaringan ko-sitasi

- Simpul: 104.
- Busur: 781.
- Density: 0,1458.
- Rata-rata derajat: 15,02.
- Ambang bobot busur: minimal 2.

Referensi yang paling sering dikutip bersama:

- An application of preservation technology in inventory control system with
  price dependent demand (4 paper).
- ABC inventory classification with multiple-criteria using weighted linear
  optimization (3 paper).
- The carbon-constrained EOQ model with carbon emission dependent demand
  (3 paper).
- Industry 4.0: A survey on technologies, applications and open research issues
  (3 paper).
- Recent trends in modeling of deteriorating inventory (3 paper).
- Perishable Inventory Theory: A Review (3 paper).
- Information Distortion in a Supply Chain: The Bullwhip Effect (3 paper).

Rujukan-rujukan itu berkisar pada manajemen inventori, klasifikasi ABC, EOQ
dengan batasan karbon, Industry 4.0, inventori yang menurun kualitasnya, dan
efek bullwhip.

### 5.4 Jaringan penulis

- Simpul: 407 penulis.
- Busur: 816.
- Density: 0,009876.
- Rata-rata derajat: 4,01.
- Penulis dengan lebih dari satu paper seed: 13.

Lina Gozali dari Tarumanagara University menulis 3 paper seed, terbanyak di
sampel ini. Penulis lain sebagian besar hanya muncul sekali. Kolaborasi penulis
di sampel ini belum membentuk satu kelompok besar.

### 5.5 Jaringan kata kunci

- Simpul: 720 kata kunci.
- Busur: 3.805.
- Density: 0,0147.
- Rata-rata derajat: 10,57.
- Kata kunci yang muncul di minimal dua paper: 104.

Kata kunci yang paling sering muncul:

- inventory management (40 paper).
- safety stock (13 paper).
- demand forecasting (11 paper).
- sensitivity analysis (7 paper).
- production planning (7 paper).
- material requirements planning (6 paper).
- Industry 4.0 (6 paper).
- economic order quantity (6 paper).

Tema inventori, stok pengaman, dan peramalan permintaan paling menonjol. Setelah
itu ada perencanaan produksi dan Industry 4.0.

### 5.6 Aplikasi dan pengujian

Aplikasi Streamlit punya sidebar untuk memilih jaringan. Tiap jaringan
menampilkan tabel ranking PageRank, graf interaktif, daftar busur, unduhan data,
dan catatan metode. Data bisa diunduh sebagai CSV atau GraphML untuk dibuka di
Gephi dan Cytoscape.

Pengujian yang sudah dilakukan:

- Kompilasi modul Python berhasil.
- Aplikasi berjalan headless dan merespons HTTP 200.
- Empat mode jaringan tampil tanpa error.
- Build Docker belum diuji lokal karena Docker tidak terpasang di komputer
  pengembang. Build pertama akan dilakukan di server kampus.

## 6. Pembahasan

PageRank pada jaringan sitasi lebih tepat dipakai untuk memeringkat referensi,
bukan paper seed. Skor tinggi diberikan ke simpul yang banyak menerima busur
masuk, dan simpul itu adalah referensi. Karena hanya ada 2 busur sesama seed,
paper seed hampir tidak saling menaikkan skor.

Ko-sitasi lebih berguna untuk pemetaan tema. Dua referensi yang sering dikutip
bersama biasanya dibahas dalam konteks yang sama. Sifatnya retrospektif karena
bergantung pada paper yang sudah terbit dan mengutip pasangan tersebut. Artinya,
ko-sitasi bagus untuk melihat dasar keilmuan, tetapi lambat menangkap tema baru.

Bibliographic coupling adalah pelengkap yang lebih prospektif. Dua paper
dihubungkan kalau punya referensi yang sama. Paper baru yang memakai referensi
serupa akan langsung terhubung, jadi kedekatan tema terkini lebih cepat
terlihat. Jaringan ini belum dibuat dan masuk daftar pengembangan.

Jaringan kata kunci memberi petunjuk tema yang dekat dengan objek penelitian.
inventory management muncul di 40 paper, jauh di atas kata kunci lain. safety
stock dan demand forecasting ada di urutan berikutnya. Untuk penelitian gudang
label, ketiganya bisa jadi titik masuk saat memilih paper.

Jaringan penulis belum menunjukkan kelompok kolaborasi yang kuat. Sebagian
besar penulis hanya muncul sekali, jadi analisis penulis lebih cocok untuk
mengenali nama kunci pada topik tertentu.

## 7. Aplikasi dan Deployment

Aplikasi dijalankan dengan Streamlit dan membaca data dari `data/processed/`.
Graf dibuat dengan pyvis, lalu ditampilkan sebagai HTML interaktif.

Untuk deployment, repo menyediakan `Dockerfile` dan `docker-compose.yml`. Port
host yang dipakai 9006, port container 8501. Container bernama
`paper-network-9006` dan diatur supaya jalan lagi setelah server restart.

Perintah di server:

```bash
git clone https://github.com/dummymhs/aplikasi-paper-network.git
cd aplikasi-paper-network
docker compose up -d --build
```

Akses: `http://IP_SERVER:9006`

Cek status dan log:

```bash
docker compose ps
docker compose logs -f
```

Hentikan layanan:

```bash
docker compose down
```

Pembagian port untuk server laboratorium dicatat di
`DAFTAR_PROJECT_SERVER_LAB.md`.

## 8. Struktur Repositori

```text
aplikasi-paper-network/
├─ app/
│  ├─ paper_fetch.py       # pengambilan metadata per DOI
│  ├─ relation_build.py    # pembersihan dan ekstraksi relasi
│  ├─ network_build.py     # pembangunan graf dan PageRank
│  ├─ network_viz.py       # visualisasi HTML pyvis
│  └─ streamlit_app.py     # antarmuka Streamlit
├─ data/
│  ├─ raw/                 # respons mentah OpenAlex dan cache referensi
│  └─ processed/           # tabel bersih, relasi, dan graf
├─ run_pipeline.py         # menjalankan tahap 1 sampai 4
├─ run_app.bat             # pembantu menjalankan aplikasi di Windows
├─ requirements.txt
├─ Dockerfile
├─ docker-compose.yml
├─ DAFTAR_PROJECT_SERVER_LAB.md
└─ README.md
```

Berkas hasil di `data/processed/`:

- `paper_master.csv`: satu baris per paper seed.
- `relasi_referensi.csv`: relasi sitasi.
- `relasi_penulis.csv` dan `relasi_kata_kunci.csv`: bahan jaringan penulis dan
  kata kunci.
- `tanpa_referensi.csv`: paper yang daftar referensinya tidak terbaca.
- `sitasi/`, `kositasi/`, `penulis/`, `kata_kunci/`: masing-masing berisi
  `nodes.csv`, `edges.csv`, dan `graph.graphml`.
- `laporan_tahap2.txt`, `ringkasan_tahap3.txt`, `ringkasan_tahap4.txt`: angka
  hasil tiap tahap.

## 9. Keterbatasan

- Data seed masih gabungan Scopus dan Web of Science. Kalau hanya Scopus,
  jumlah paper ber-DOI menjadi 105. Kalau hanya WoS, tinggal 20.
- Sebanyak 9 paper tidak punya daftar referensi, jadi tidak menyumbang busur
  sitasi.
- Satu paper tidak ditemukan di OpenAlex.
- Hanya 12 dari 115 paper yang PDF-nya berhasil diunduh. Analisis bertumpu pada
  metadata dan daftar referensi.
- Busur sitasi antarpaper seed sangat sedikit, jadi PageRank sitasi lebih
  berguna untuk referensi.
- Bibliographic coupling belum ada.
- Build Docker belum diuji lokal.

## 10. Kesimpulan

Pipeline berhasil mengambil dan membersihkan metadata 113 paper, mengekstrak
3.355 referensi unik, dan membangun empat jaringan yang bisa dijelajahi lewat
aplikasi Streamlit. Ko-sitasi dan kata kunci memberi gambaran tema yang lebih
jelas daripada sitasi antarpaper seed. Aplikasi sudah disiapkan untuk server
kampus di port 9006.

Pekerjaan berikutnya: menambahkan bibliographic coupling dan menyaring paper
seed ke satu basis data.

## 11. Referensi

- Brin, S., & Page, L. (1998). The anatomy of a large-scale hypertextual Web
  search engine. Computer Networks and ISDN Systems, 30(1-7), 107-117.
- Kessler, M. M. (1963). Bibliographic coupling between scientific papers.
  American Documentation, 14(1), 10-25.
- Priem, J., Piwowar, H., & Orr, R. (2022). OpenAlex: A fully-open index of
  scholarly works, authors, venues, institutions, and concepts.
  arXiv:2205.01833.
- Small, H. (1973). Co-citation in the scientific literature: A new measure of
  the relationship between two documents. Journal of the American Society for
  Information Science, 24(4), 265-269.
