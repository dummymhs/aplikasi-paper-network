# Aplikasi Jaringan Paper (SLR)

Pipeline untuk tugas SLR: ambil metadata paper, bersihkan, ekstrak relasi,
bangun empat jaringan (sitasi, ko-sitasi, penulis, kata kunci), lalu tampilkan
di Streamlit.

Sumber metadata: OpenAlex (utama), Crossref (cadangan kalau OpenAlex tidak
punya paper atau tidak punya daftar referensi). Keduanya tidak butuh API key,
cukup email untuk polite pool.

## Struktur folder

```
aplikasi-paper-network/
├─ app/
│  ├─ paper_fetch.py     # tahap 1: ambil metadata mentah per DOI
│  ├─ relation_build.py  # tahap 2: bersihkan, cocokkan, susun relasi
│  ├─ network_build.py   # tahap 3-4: graph + PageRank
│  ├─ network_viz.py     # HTML pyvis
│  └─ streamlit_app.py   # antarmuka
├─ data/
│  ├─ raw/
│  │  ├─ papers/             # satu JSON per paper (respons mentah)
│  │  └─ referensi_detail.json
│  └─ processed/
│     ├─ paper_master.csv
│     ├─ relasi_referensi.csv
│     ├─ relasi_penulis.csv
│     ├─ relasi_kata_kunci.csv
│     ├─ laporan_tahap2.txt
│     ├─ ringkasan_tahap3.txt
│     ├─ ringkasan_tahap4.txt
│     ├─ sitasi/      # nodes.csv, edges.csv, graph.graphml
│     ├─ kositasi/    # nodes.csv, edges.csv, graph.graphml
│     ├─ penulis/     # nodes.csv, edges.csv, graph.graphml
│     └─ kata_kunci/  # nodes.csv, edges.csv, graph.graphml
├─ run_pipeline.py
├─ run_app.bat
├─ requirements.txt
├─ Dockerfile
├─ docker-compose.yml
├─ DAFTAR_PROJECT_SERVER_LAB.md
└─ README.md
```

## Cara jalan

```
python run_pipeline.py --tahap 1234
```

Atau bertahap:

```
python run_pipeline.py --tahap 12   # ambil metadata + susun relasi
python run_pipeline.py --tahap 3    # graph sitasi + ko-sitasi
python run_pipeline.py --tahap 4    # graph penulis + kata kunci
```

Default CSV masukan: `Code/1_skrip_python/slr_tpl/hasil_gabungan.csv`.
Ganti dengan `--csv "path/lain.csv"` kalau sumbernya beda.

Tahap 1 dan 2 aman diulang: file yang sudah ada dilewati, kecuali pakai
`--ulang`. Detail referensi disimpan di cache, jadi tahap 2 berikutnya cepat.

Buka aplikasinya:

```
streamlit run app/streamlit_app.py
```

Atau klik dua kali `run_app.bat`.

## Deploy di server kampus (Docker)

Image menjalankan Streamlit di port 8501. Di `docker-compose.yml`, port host
sisi kiri diset 9001 sesuai pembagian nomor mahasiswa, sedangkan port
container tetap 8501.

```bash
docker compose up -d --build
```

Buka `http://IP_SERVER:9001`. Kalau nomor port yang diberikan berbeda, ubah
angka kiri pada bagian `ports` di `docker-compose.yml`, lalu jalankan ulang
`docker compose up -d`.

Perintah lain:

```bash
docker compose ps
docker compose logs -f
docker compose down
```

Daftar project dan pembagian port ada di `DAFTAR_PROJECT_SERVER_LAB.md`.

## Hasil

Data bersih (tahap 2):

- `paper_master.csv` — satu baris per paper.
- `relasi_referensi.csv` — busur sitasi.
- `relasi_penulis.csv`, `relasi_kata_kunci.csv` — bahan jaringan penulis
  dan kata kunci.
- `tanpa_referensi.csv` — paper yang daftar referensinya tidak kebaca.

Jaringan (tahap 3-4), masing-masing punya `nodes.csv`, `edges.csv`,
`graph.graphml`:

- `sitasi/` — 3.466 simpul, 3.513 busur.
- `kositasi/` — 104 simpul, 781 busur (bobot busur minimal 2).
- `penulis/` — 407 simpul, 816 busur.
- `kata_kunci/` — 720 simpul, 3.805 busur.

GraphML bisa dibuka di Gephi atau Cytoscape. Kolom PageRank sudah dihitung
dengan alpha 0.85.

## Cara demo (5 menit)

1. Buka aplikasi. Halaman awal jaringan Sitasi, sekitar 249 simpul. Tunjuk
   simpul oranye: itu 113 paper hasil crawl. Hover satu simpul, tunjukkan
   judul, tahun, DOI, dan PageRank.
2. Pindah ke Ko-sitasi. Graph jadi 104 simpul, lebih padat. Nyalakan animasi
   fisika sebentar, tunjukkan klaster referensi yang sering dikutip bareng.
   Matikan lagi.
3. Pindah ke Penulis. Cari "Gozali" di tab Ranking. Tunjukkan Lina Gozali
   menulis 3 paper seed.
4. Pindah ke Kata kunci. Tunjukkan inventory management muncul di 40 paper,
   safety stock 13, demand forecasting 11. Ini yang paling cepat menunjukkan
   topik skripsi nyambung ke klaster mana.
5. Buka tab Ranking, urutkan kolom PageRank, lalu sebutkan bahwa PageRank
   mengukur simpul yang paling sering dijadikan rujukan.
6. Buka tab Daftar Busur untuk menunjukkan relasi mentahnya.
7. Buka tab Unduh Data, tunjukkan GraphML bisa dibuka di Gephi. Unduh satu
   HTML graph sebagai bukti visual interaktif.
8. Tutup dengan tab Catatan: 104 dari 113 paper punya daftar referensi,
   3.353 referensi unik, dan alasan kenapa busur sesama seed cuma 2.

## Catatan

Jaringan sitasi punya 3.466 simpul dan 3.513 busur, tapi hanya 2 busur yang
menghubungkan sesama paper seed. Itu karena kueri masih lebar. Ko-sitasi dan
kata kunci lebih berguna untuk melihat klaster tema.
