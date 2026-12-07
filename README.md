# Laporan Proyek Aplikasi Jaringan Paper SLR

Mata kuliah: Pencarian dan Penambangan Web
NIM: 230411100060

## 1. Ringkasan

Proyek ini membangun aplikasi analisis jaringan paper untuk memetakan literatur
pada tema sistem informasi gudang label. Objek yang dibahas mencakup
pencatatan stok, pengukuran berat, diameter, dan panjang, penetapan harga, serta
perencanaan kebutuhan produksi.

Data paper dikumpulkan dari Scopus dan Web of Science, lalu metadata dan daftar
referensinya diambil dari OpenAlex dengan Crossref sebagai cadangan. Dari 115
baris unik hasil penggabungan, 113 paper memiliki DOI dan diproses menjadi empat
jaringan: sitasi, ko-sitasi, penulis, dan kata kunci. Setiap simpul dihitung
PageRank-nya dengan alpha 0,85.

Hasil utama menunjukkan bahwa jaringan sitasi didominasi oleh referensi di luar
kumpulan paper seed. Jaringan ko-sitasi lebih informatif untuk melihat dasar
keilmuan suatu tema, sedangkan jaringan kata kunci menunjukkan topik yang paling
sering muncul, yaitu inventory management, safety stock, dan demand forecasting.
Aplikasi Streamlit dan konfigurasi Docker disiapkan untuk deployment di server
laboratorium kampus pada port 9005.

## 2. Latar Belakang dan Tujuan

Penelitian pada tema gudang label membutuhkan pemetaan literatur yang tidak
hanya melihat satu paper, tetapi juga hubungan antarpaper melalui referensi.
Pemetaan semacam ini berguna untuk mengetahui paper yang menjadi rujukan
bersama, kelompok tema yang terbentuk, penulis yang aktif, dan kata kunci yang
sering dipakai.

Tujuan proyek ini adalah:

1. Menyusun pipeline pengambilan dan pembersihan metadata paper secara
   reprodusibel.
2. Membangun jaringan sitasi dan ko-sitasi dari daftar referensi paper seed.
3. Membangun jaringan penulis dan kata kunci dari metadata yang sama.
4. Menyediakan aplikasi visual interaktif yang dapat dipakai untuk eksplorasi
   dan mendukung penyusunan systematic literature review.
5. Menyiapkan paket deployment agar aplikasi dapat dijalankan di server kampus.

## 3. Ruang Lingkup

Ruang lingkup proyek dibatasi sebagai berikut.

- Periode publikasi data adalah 2021 sampai 2026. Sebagian paper bertanggal 2021
  karena tahun terbit daring berbeda dengan tahun terbit cetak.
- Paper seed berasal dari penggabungan Scopus dan Web of Science. Setelah
  deduplikasi terdapat 115 baris unik, dan 113 di antaranya memiliki DOI.
- Metadata diambil dari OpenAlex. Crossref dipakai sebagai cadangan ketika
  OpenAlex tidak menyediakan paper atau daftar referensinya.
- Analisis dibangun dari metadata dan daftar referensi, bukan dari isi penuh
  PDF. Hal ini karena sebagian besar PDF berada di balik paywall.
- Jaringan yang dibangun ada empat: sitasi, ko-sitasi, penulis, dan kata kunci.
  Bibliographic coupling belum termasuk dalam versi ini dan dicatat sebagai
  pengembangan lanjutan.

## 4. Metodologi

Pipeline terdiri atas empat tahap yang dijalankan berurutan. Seluruh tahap
tersimpan dalam satu repositori agar hasil dapat diulang.

### 4.1 Tahap 1: Pengambilan metadata

Setiap DOI dari daftar seed diambil metadata-nya dari OpenAlex. Respons mentah
disimpan sebagai satu berkas JSON per paper di `data/raw/papers/`. Detail
referensi disimpan di `data/raw/referensi_detail.json` sebagai cache agar tahap
berikutnya tidak perlu mengunduh ulang.

### 4.2 Tahap 2: Pembersihan dan ekstraksi relasi

Metadata yang terkumpul dinormalisasi, terutama pada DOI, judul, tahun, penulis,
dan kata kunci. Referensi setiap paper dicocokkan dengan paper seed lain dan
dengan referensi lain berdasarkan DOI atau ID OpenAlex. Tahap ini menghasilkan
`paper_master.csv`, `relasi_referensi.csv`, `relasi_penulis.csv`,
`relasi_kata_kunci.csv`, dan `tanpa_referensi.csv`.

### 4.3 Tahap 3: Jaringan sitasi dan ko-sitasi

Jaringan sitasi adalah graf berarah dari paper pengutip ke paper yang dikutip.
PageRank dihitung pada graf penuh dengan alpha 0,85.

Jaringan ko-sitasi adalah graf tak berarah yang menghubungkan dua referensi
apabila keduanya dikutip bersama oleh paper seed yang sama. Bobot busur
menunjukkan jumlah paper seed yang mengutip pasangan tersebut. Pasangan dengan
bobot satu dibuang agar graf tidak terlalu padat.

### 4.4 Tahap 4: Jaringan penulis dan kata kunci

Jaringan penulis menghubungkan dua penulis yang pernah menulis bersama. Bobot
busur menunjukkan jumlah paper yang mereka tulis bersama.

Jaringan kata kunci menghubungkan dua kata kunci yang muncul pada paper yang
sama. Bobot busur menunjukkan jumlah paper tempat keduanya muncul bersamaan.

### 4.5 Perangkat yang digunakan

Pipeline ditulis dalam Python 3.12 dengan pandas untuk pengolahan tabel,
NetworkX untuk graf dan PageRank, pyvis untuk visualisasi HTML, Streamlit untuk
antarmuka, serta Docker untuk deployment.

## 5. Hasil

### 5.1 Dataset dan metadata

- Paper seed yang diproses: 113 paper dengan DOI unik.
- Komposisi sumber awal: 93 paper hanya Scopus, 12 paper ada di Scopus dan WoS,
  serta 8 paper hanya WoS.
- Metadata ditemukan di OpenAlex: 112 paper. Satu paper tidak ditemukan.
- Paper yang memiliki daftar referensi: 104 dari 113, atau 92 persen.
- Paper tanpa daftar referensi: 9 paper, dicatat di `tanpa_referensi.csv`.
- Referensi mentah: 3.513. Setelah deduplikasi menjadi 3.355 referensi unik,
  dan 3.331 di antaranya memiliki judul atau DOI.
- Rata-rata referensi per paper: 31,1. Median 25. Jumlah terbanyak pada satu
  paper: 140.
- Seluruh 113 paper memiliki data penulis, dan 112 paper memiliki kata kunci.
- Abstrak tersedia untuk 80 paper, dan 41 paper berstatus akses terbuka.

### 5.2 Jaringan sitasi

- Simpul: 3.466.
- Busur: 3.513.
- Density: 0,000293.
- Rata-rata derajat: 2,03.
- Paper seed: 113. Paper referensi: 3.353.
- Busur yang menghubungkan sesama paper seed: 2.

Jaringan ini menunjukkan bahwa paper seed lebih banyak mengutip referensi di
luar kumpulan seed. Hanya dua pasang paper seed yang saling mengutip. Kondisi
ini wajar karena kueri pencarian masih cukup lebar sehingga 113 paper tersebar
pada beberapa submasalah yang berbeda.

### 5.3 Jaringan ko-sitasi

- Simpul: 104.
- Busur: 781.
- Density: 0,1458.
- Rata-rata derajat: 15,02.
- Ambang bobot busur: minimal 2.

Referensi yang paling sering dikutip bersama adalah:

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

Klaster ini menunjukkan dasar keilmuan yang dipakai bersama oleh paper seed,
yaitu manajemen inventori, klasifikasi ABC, EOQ dengan batasan karbon,
teknologi Industry 4.0, inventori yang mengalami penurunan kualitas, dan
efek bullwhip.

### 5.4 Jaringan penulis

- Simpul: 407 penulis.
- Busur: 816.
- Density: 0,009876.
- Rata-rata derajat: 4,01.
- Penulis dengan lebih dari satu paper seed: 13.

Penulis dengan paper seed terbanyak adalah Lina Gozali dari Tarumanagara
University dengan 3 paper. Sebagian besar penulis lain hanya muncul pada satu
paper. Struktur ini menunjukkan bahwa kolaborasi penulis pada sampel ini
tersebar dan belum membentuk satu kelompok besar yang dominan.

### 5.5 Jaringan kata kunci

- Simpul: 720 kata kunci.
- Busur: 3.805.
- Density: 0,0147.
- Rata-rata derajat: 10,57.
- Kata kunci yang muncul pada minimal dua paper: 104.

Kata kunci yang paling sering muncul adalah:

- inventory management (40 paper).
- safety stock (13 paper).
- demand forecasting (11 paper).
- sensitivity analysis (7 paper).
- production planning (7 paper).
- material requirements planning (6 paper).
- Industry 4.0 (6 paper).
- economic order quantity (6 paper).

Hasil ini menunjukkan bahwa tema inventori, stok pengaman, dan peramalan
permintaan menjadi inti literatur yang dikumpulkan. Kata kunci lain mengarah
pada perencanaan produksi dan teknologi Industry 4.0.

### 5.6 Aplikasi dan pengujian

Aplikasi Streamlit menampilkan empat jaringan melalui sidebar. Setiap jaringan
memiliki tabel ranking PageRank, grafik interaktif, daftar busur, unduhan data,
dan catatan metode. Data dapat diunduh sebagai CSV atau GraphML untuk dibuka di
Gephi dan Cytoscape.

Pengujian yang dilakukan:

- Kompilasi seluruh modul Python berhasil.
- Aplikasi dijalankan dalam mode headless dan merespons HTTP 200.
- Keempat mode jaringan berhasil dirender tanpa error.
- Konfigurasi Docker belum diuji dengan build lokal karena Docker belum
  terpasang di komputer pengembang. Build pertama dilakukan di server kampus.

## 6. Pembahasan

Jaringan sitasi pada proyek ini lebih tepat dipakai untuk melihat paper yang
menjadi rujukan, bukan untuk memeringkat paper seed. Hal ini karena PageRank
pada graf sitasi memberi skor tinggi kepada simpul yang banyak menerima busur
masuk, dan simpul tersebut adalah referensi. Hanya dua busur yang menghubungkan
sesama paper seed, sehingga paper seed hampir tidak saling memperkuat skor.

Jaringan ko-sitasi memberikan gambaran yang lebih berguna untuk pemetaan tema.
Dua referensi yang sering dikutip bersama menandakan keduanya dianggap relevan
dalam satu pembahasan. Sifat ko-sitasi adalah retrospektif karena bergantung
pada paper yang sudah terbit dan mengutip pasangan tersebut. Karena itu,
ko-sitasi cocok untuk melihat dasar keilmuan, tetapi lambat menangkap tema yang
baru muncul.

Bibliographic coupling adalah pelengkap yang lebih prospektif. Dua paper
dihubungkan apabila keduanya memiliki referensi yang sama. Paper yang baru
terbit tetapi memakai referensi yang sama dengan paper lain akan langsung
terhubung, sehingga kedekatan tema terkini lebih cepat terlihat. Jaringan ini
belum dibangun pada versi saat ini dan menjadi pengembangan lanjutan yang
paling relevan dengan arahan dosen.

Jaringan kata kunci memberi petunjuk tema yang paling dekat dengan objek
penelitian. inventory management muncul pada 40 paper, jauh di atas kata kunci
lain. safety stock dan demand forecasting menempati urutan berikutnya. Untuk
penelitian tentang gudang label, ketiga kata kunci tersebut dapat dipakai
sebagai titik masuk ketika memilih paper yang akan dibaca lebih lanjut.

Jaringan penulis belum memperlihatkan kelompok kolaborasi yang kuat. Sebagian
besar penulis hanya muncul sekali, sehingga analisis penulis lebih cocok dipakai
untuk mengenali penulis kunci pada topik tertentu, bukan untuk memetakan seluruh
komunitas riset.

## 7. Implementasi dan Deployment

Aplikasi dijalankan dengan Streamlit dan membaca data hasil pipeline dari
`data/processed/`. Visualisasi graf dibuat dengan pyvis dan ditampilkan sebagai
HTML interaktif di dalam aplikasi.

Untuk deployment, repositori menyediakan `Dockerfile` dan `docker-compose.yml`.
Port host yang dipakai adalah 9005, sedangkan port di dalam container adalah
8501. Container diberi nama `paper-network-9005` dan diatur agar otomatis
berjalan ulang kecuali dihentikan.

Perintah deployment di server:

```bash
git clone https://github.com/dummymhs/aplikasi-paper-network.git
cd aplikasi-paper-network
docker compose up -d --build
```

Aplikasi diakses melalui `http://IP_SERVER:9005`.

Pemeriksaan status dan log:

```bash
docker compose ps
docker compose logs -f
```

Penghentian layanan:

```bash
docker compose down
```

Daftar project dan pembagian port untuk server laboratorium dicatat di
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

Berkas hasil utama di `data/processed/`:

- `paper_master.csv`: satu baris per paper seed.
- `relasi_referensi.csv`: relasi sitasi.
- `relasi_penulis.csv` dan `relasi_kata_kunci.csv`: bahan jaringan penulis dan
  kata kunci.
- `tanpa_referensi.csv`: paper yang daftar referensinya tidak terbaca.
- `sitasi/`, `kositasi/`, `penulis/`, `kata_kunci/`: masing-masing berisi
  `nodes.csv`, `edges.csv`, dan `graph.graphml`.
- `laporan_tahap2.txt`, `ringkasan_tahap3.txt`, `ringkasan_tahap4.txt`: laporan
  angka hasil setiap tahap.

## 9. Keterbatasan

- Data seed berasal dari gabungan Scopus dan Web of Science. Versi ini belum
  difilter ke satu basis data. Jika hanya Scopus yang dipakai, jumlah paper
  ber-DOI menjadi 105; jika hanya WoS, jumlahnya 20.
- Sebanyak 9 paper tidak memiliki daftar referensi, sehingga tidak menyumbang
  busur sitasi.
- Satu paper tidak ditemukan di OpenAlex.
- Hanya 12 dari 115 paper yang PDF-nya berhasil diunduh. Analisis karena itu
  bertumpu pada metadata dan daftar referensi.
- Jaringan sitasi antarpaper seed sangat jarang, sehingga PageRank sitasi lebih
  tepat dipakai untuk memeringkat referensi.
- Bibliographic coupling belum tersedia.
- Build Docker belum diuji secara lokal karena keterbatasan lingkungan
  pengembang.

## 10. Kesimpulan

Pipeline berhasil mengambil dan membersihkan metadata 113 paper, mengekstrak
3.355 referensi unik, serta membangun empat jaringan yang dapat dieksplorasi
melalui aplikasi Streamlit. Jaringan ko-sitasi dan kata kunci memberikan
gambaran tema yang lebih jelas daripada jaringan sitasi antarpaper seed.
Aplikasi telah disiapkan untuk deployment di server kampus pada port 9005.

Pengembangan berikutnya yang paling relevan adalah menambahkan bibliographic
coupling dan menyaring data seed ke satu basis data, sesuai arahan evaluasi.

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
