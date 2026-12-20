# Catatan teknis Lembah-Senja 0.3.0

## Struktur proyek

| Berkas | Tanggung jawab |
|---|---|
| [project.godot](../project.godot) | Godot 4.5.1, Compatibility, orientasi landscape, area acuan 960 × 540 dan perluasan kanvas |
| [utama.tscn](../utama.tscn) | Adegan utama dengan akar Node2D |
| [utama.gd](../skrip/utama.gd) | Input, pergerakan, menu, gambar atlas, audio, perdagangan dan perpindahan lokasi |
| [kehidupan.gd](../skrip/kehidupan.gd) | Model kebun, cuaca, kalender, cerita, pertumbuhan dan penyimpanan |
| [warga.gd](../skrip/warga.gd) | Identitas warga, rutinitas berdasarkan fase waktu, perpindahan dan respons jarak |
| [uji.gd](uji.gd) | Uji integrasi lokal. Folder dok diabaikan saat ekspor |
| [export_presets.cfg](../export_presets.cfg) | APK rilis untuk ARMv7, ARM64, x86 dan x86_64 |

Gambar latar dan atlas tersimpan di folder seni. Klik kiri atau ketukan dipetakan ke koordinat permainan setelah pengurangan offset kanvas. Pada layar lebar atau tablet, latar memakai seluruh kanvas. Kontrol utama mengikuti tepi dan menu dialog tetap di tengah. Koordinat ketukan dikonversi ke ruang dunia memakai skala masing-masing sumbu. Bentuk latar dapat sedikit berubah pada rasio yang berbeda. Gerak memakai tujuan langsung yang dibatasi zona per lokasi. Tidak ada navigasi grid atau tabrakan per objek. Warga berpindah lokasi pada perubahan fase dan bergerak menuju titik kegiatan. Percakapan singkat berubah menurut waktu atau jumlah hati.

## Membuka dan menjalankan

Gunakan Godot Engine 4.5.1 edisi standar. Impor project.godot dan jalankan adegan utama dengan F5. Contoh perintah di bawah mengasumsikan executable Godot tersedia sebagai godot di PATH dan terminal berada di akar proyek.

```powershell
godot --headless --import
godot --headless --quit-after 300
godot --headless --script dok/uji.gd --quit-after 160
godot --headless --script dok/pembaruan.gd --quit-after 130
godot --resolution 1200x540 --script dok/gerak.gd --quit-after 600
```

Periksa keluaran untuk SCRIPT ERROR dan ERROR, termasuk bila kode keluar bernilai nol. Pengujian harus mencetak LULUS. Skenario meliputi petak terakhir, pemakaian bibit, panen, penyiraman, ternak harian, penangkapan ikan, memasak, semua bab, interaksi harian, pernikahan, kelahiran, tunggangan, pingsan, pemuatan data dan pembukaan menu. Slot uji 90873 terpisah dari slot pemain.

Untuk memperbarui tangkapan layar dari sumber, jalankan perintah berikut. Perintah menulis ulang empat belas PNG di folder dok.

```powershell
godot --resolution 1200x540 -- --potret
```

[Suasana](../skrip/suasana.gd) mengendalikan enam pemutar audio untuk cuaca, kendaraan, aksi, hewan, langkah dan menu. WAV dapat dibuat ulang dengan `node dok/bunyi.cjs`. OGG memakai rekaman yang dicatat di KREDIT.txt. Pengujian pembaruan menggunakan slot 90874. Pengujian gerak menulis pratinjau di folder rilis, yang harus sudah ada.

## Animasi dan audio versi 0.3.0

[Gerak desa](../skrip/gerak_desa.gd) memakai enam atlas lokal. Titik acuan terletak di kaki aktor. Satu transformasi membalik seluruh pose pesepeda. Jarak warga, bukan jam perangkat, menentukan bingkai langkah. Siklus ternak bergantian antara gerak dan makan. Setelan volume_kaki bernilai 1 saat membuka slot lama.

Dari akar proyek, buat folder rilis dengan berkas .gdignore di dalamnya sebelum merekam. Pengujian siklus membuat tangkapan layar di rilis. Cuplikan menggunakan data sementara tanpa menyimpan ke slot pemain.

```powershell
godot --resolution 1200x540 --script dok/siklus.gd --quit-after 240
godot --resolution 1200x540 --fixed-fps 24 --write-movie rilis/kebun.avi --script dok/cuplikan.gd --quit-after 501
```

## Data pemain

Tiga berkas user://kebun1.dat sampai user://kebun3.dat berisi Dictionary yang ditulis dengan store_var tanpa objek. Setiap petak berisi indeks tanaman, umur dan status basah. Nilai -1 berarti rumput, -2 berarti tanah gembur. Data ditulis ke berkas .baru, salinan sebelumnya disimpan sebagai .bak, lalu berkas baru menggantikan yang aktif. Saat memuat, permainan mencoba cadangan jika struktur utama gagal divalidasi. Saat membaca versi 0.1.0, lengkapi() menambah pengaturan, riwayat makan, status pesanan dan delapan posisi baru di setiap daftar hubungan. Tidak ada sinkronisasi awan.

## Ekspor untuk pemilik

Pasang templat ekspor Android yang sesuai dengan Godot 4.5.1. Atur direktori OpenJDK 17 dan Android SDK pada pengaturan editor. Build rilis ini memakai Android Build Tools 35.0.0, API target 35 dan minimum 24. Paket aplikasi bernama id.hairift.lembahsenja.

Skrip [ekspor.ps1](../ekspor.ps1) memakai kunci pemilik di luar Git, berkas rilis.jks dengan alias senja dan kata sandi terenkripsi Windows dalam kunci.dpapi. Skrip meneruskan kredensial ke proses Godot melalui lingkungan sementara. Cadangkan keystore dan kata sandi secara aman sebelum memindahkan komputer. Berkas DPAPI terikat pada akun dan komputer Windows. Pembaruan memerlukan kunci penandatangan yang sama dan version/code lebih tinggi.

```powershell
./ekspor.ps1 -Godot godot
apksigner verify --verbose --print-certs rilis/Lembah-Senja.apk
aapt dump badging rilis/Lembah-Senja.apk
zipalign -c -P 16 4 rilis/Lembah-Senja.apk
Get-FileHash rilis/Lembah-Senja.apk -Algorithm SHA256
```

Pastikan alat Android tersedia di PATH. Bandingkan hash APK dengan SHA256SUMS.txt pada rilis. Sidik jari SHA-256 sertifikat versi ini adalah `51be2c7cec79482faa3fb87f482d3e8aaad1201685410b859637170620bdba26`.

## Pemeriksaan sebelum pembaruan

- Coba pemasangan bersih dan pembaruan di perangkat uji. Verifikasi simpanan lama dapat dimuat sebelum mendistribusikan pembaruan.
- Uji rasio 16:9, 20:9 dan 4:3, termasuk papan ketik Android dan area kamera layar.
- Periksa interaksi petak tepi, pindah lokasi saat berkendara, musik ketika aplikasi dijeda, penggunaan tanpa jaringan dan pemulihan setelah proses ditutup.
- Periksa nama paket, izin jaringan, empat ABI, tanda tangan dan ukuran paket pada artefak akhir.
- Daftar ini merupakan panduan pengujian. Hasil aktual per versi dicatat di halaman rilis.
