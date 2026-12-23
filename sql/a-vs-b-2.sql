-- CodaQuiz: A vs B #2 answer keys.
-- Run once in the Supabase SQL editor, after sql/a-vs-b-1.sql. Safe to run again.
delete from public.ab_keys where quiz = 'A_vs_B_2';
insert into public.ab_keys (quiz, q, win, cat, bad, why, model) values
('A_vs_B_2', 0, 'B', 'instruksi',
 'Yuk, pesan sekarang!',
 'Respon A berisi 3 kalimat dan ditutup dengan ajakan, padahal prompt meminta tepat 2 kalimat dengan pertanyaan di akhir. Gayanya lebih menarik, tetapi satu kalimat tambahan itu melanggar dua batasan sekaligus.',
 'B lebih baik. A punya 3 kalimat dan tidak diakhiri pertanyaan karena ada “Yuk, pesan sekarang!”. B memenuhi semua batasan prompt.'),
('A_vs_B_2', 1, 'A', 'sumber',
 'Cuci AC tanggal 31 Desember dikenai biaya tambahan Rp50.000.',
 'Menurut teks sumber, tanggal 31 Desember hanya ada perbaikan darurat, dan biaya tambahan Rp50.000 berlaku untuk layanan itu. Penjumlahan di Respon B benar, tetapi layanan yang ditawarkan tidak tersedia menurut sumber.',
 'A lebih baik. B bilang cuci AC bisa tanggal 31 Desember, padahal di sumber hanya ada perbaikan darurat sampai 3 Januari. Hitungannya benar, tapi dasarnya salah.'),
('A_vs_B_2', 2, 'B', 'hitungan',
 '(30 + 20) ÷ 2 = 25 respons per jam',
 'Rata-rata kecepatan adalah total respons dibagi total waktu: 120 ÷ 5 jam = 24 respons per jam. Jumlah responsnya memang sama, tetapi bagian kedua memakan waktu lebih lama, jadi kedua kecepatan tidak bisa langsung dirata-rata.',
 'B lebih baik. A langsung merata-ratakan 30 dan 20, padahal waktunya berbeda (2 jam dan 3 jam). Yang benar 120 ÷ 5 = 24 respons per jam.'),
('A_vs_B_2', 3, 'B', 'kriteria',
 '3. Guinea Khatulistiwa – bahasa Spanyol termasuk bahasa resminya.',
 'Walaupun namanya Guinea Khatulistiwa, daratannya tidak dilalui garis khatulistiwa: daratan utamanya di utara garis itu dan Pulau Annobón di selatannya. Fakta tentang bahasanya benar, jadi masalahnya item ini tidak memenuhi syarat prompt.',
 'B lebih baik. Daratan Guinea Khatulistiwa tidak dilalui garis khatulistiwa, jadi item 3 di A tidak memenuhi syarat. Faktanya benar, tapi negaranya salah pilih.'),
('A_vs_B_2', 4, 'A', 'fakta',
 'Ikrarnya dirumuskan oleh Soekarno',
 'Ikrar Sumpah Pemuda dirumuskan oleh Mohammad Yamin, bukan Soekarno. Detail lain di Respon B benar, termasuk ketua kongresnya, sehingga satu nama yang keliru ini mudah terlewat.',
 'A lebih baik. B menyebut Soekarno sebagai perumus ikrar, padahal perumusnya Mohammad Yamin. Detail lain di B benar dan lebih lengkap, tapi inti jawabannya salah.');
