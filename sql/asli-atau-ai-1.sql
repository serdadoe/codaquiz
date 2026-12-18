-- CodaQuiz: Asli atau AI? #1
-- Run once in the Supabase SQL editor (project sjdnsotagpulopfzfvvf), after sql/a-vs-b-1.sql.
-- Creates the Asli atau AI? answer keys and two functions the page calls.
-- Results go into the existing ab_results table (quiz_name = 'Asli_atau_AI_1'), so no new results table.
-- Safe to run again: it replaces the keys for Asli_atau_AI_1 and keeps existing results.

-- 1. Answer keys. No policies, so the public key cannot read this table directly.
create table if not exists public.aa_keys (
  quiz   text   not null,
  q      int    not null,
  ans    text   not null check (ans in ('asli','ai')),
  cats   text[] not null check (cats <@ array['tangan','teks','cahaya','latar']::text[] and cardinality(cats) between 1 and 2),
  why    text   not null,
  model  text   not null,   -- sample reason
  credit text   not null,   -- image source, shown after checking
  primary key (quiz, q)
);
alter table public.aa_keys enable row level security;
revoke all on public.aa_keys from anon, authenticated;

-- 2. One question's key, asked for after the player checks that question.
create or replace function public.aa_key(p_quiz text, p_q int)
returns json language sql stable security definer set search_path = public as $$
  select json_build_object('ans', ans, 'cats', cats, 'why', why, 'model', model, 'credit', credit)
  from public.aa_keys where quiz = p_quiz and q = p_q;
$$;

-- 3. Score on the server and save. 1 point for the right Asli/AI decision,
--    +1 for each ticked clue area that is in the key (only when the decision is right).
--    Players may tick several areas; p_cats holds one comma-joined string per question, e.g. 'teks,tangan'.
--    One wrong area means 0 clue points for that question. Max per question = 1 + number of key areas.
create or replace function public.aa_submit(p_quiz text, p_name text, p_picks text[], p_cats text[], p_time_ms int)
returns json language plpgsql volatile security definer set search_path = public as $$
declare
  n int; k record; s int := 0; po int := 0; ro int := 0; tot int := 0; h int; nm text; cs text[];
begin
  nm := left(btrim(regexp_replace(coalesce(p_name, ''), '\s+', ' ', 'g')), 40);
  if nm = '' then raise exception 'name required'; end if;
  select count(*) into n from public.aa_keys where quiz = p_quiz;
  if n = 0 then raise exception 'unknown quiz'; end if;
  if coalesce(array_length(p_picks, 1), 0) <> n or coalesce(array_length(p_cats, 1), 0) <> n then
    raise exception 'wrong number of answers';
  end if;
  if p_time_ms is null or p_time_ms < 0 or p_time_ms > 86400000 then raise exception 'bad time'; end if;
  for k in select q, ans, cats from public.aa_keys where quiz = p_quiz order by q loop
    tot := tot + 1 + cardinality(k.cats);
    if p_picks[k.q + 1] = k.ans then
      s := s + 1; po := po + 1;
      cs := string_to_array(nullif(p_cats[k.q + 1], ''), ',');
      if cs is not null and cardinality(cs) > 0 and cs <@ k.cats then
        select count(distinct c) into h from unnest(cs) as c;
        s := s + h; ro := ro + h;
      end if;
    end if;
  end loop;
  insert into public.ab_results (quiz_name, player_name, score, picks_ok, reasons_ok, total, time_ms)
  values (p_quiz, nm, s, po, ro, tot, p_time_ms);
  return json_build_object('score', s, 'picks_ok', po, 'reasons_ok', ro, 'total', tot);
end;
$$;

revoke all on function public.aa_key(text, int) from public;
revoke all on function public.aa_submit(text, text, text[], text[], int) from public;
grant execute on function public.aa_key(text, int) to anon, authenticated;
grant execute on function public.aa_submit(text, text, text[], text[], int) to anon, authenticated;

-- 4. Keys for Asli atau AI? #1 (q starts at 0).
delete from public.aa_keys where quiz = 'Asli_atau_AI_1';
insert into public.aa_keys (quiz, q, ans, cats, why, model, credit) values
('Asli_atau_AI_1', 0, 'ai', array['teks','tangan'],
 'Tulisan besar di sertifikat mirip kata "Entrepreneur", tapi hurufnya salah, dan baris-baris kecil di bawahnya hanya coretan yang tidak bisa dibaca. Tangan-tangan yang bertepuk di sisi kiri juga bentuk jarinya tidak wajar. Foto asli acara penghargaan hampir selalu punya tulisan yang terbaca.',
 'AI. Judul sertifikatnya salah eja dan teks kecilnya tidak terbaca sama sekali. Jari tangan yang bertepuk di kiri juga aneh.',
 'Wikimedia Commons, "Leerparadijs Deelcertificaat.png" oleh BeeBringer, dibuat dengan AI. Lisensi CC0.'),
('Asli_atau_AI_1', 1, 'asli', array['teks','latar'],
 'Koran yang dibaca bapak itu terbaca jelas: ada rubrik "TOTAL SPORT" dan judul berita yang masuk akal. Latar pasarnya juga rapi secara detail: keranjang, plastik, lampu, dan pembeli lain semuanya berbentuk jelas dan terpisah. Foto diambil di Pasar Denpasar, Bali.',
 'Asli. Tulisan di koran terbaca jelas dan masuk akal, dan setiap benda di latar pasar berbentuk jelas.',
 'Wikimedia Commons, "Various birds eggs for sale in Denpasar market..JPG" oleh Rudolph.A.furtado, Pasar Denpasar, 31 Agustus 2014. Lisensi CC0. Bagian bawah dipotong untuk menutup cap tanggal kamera.'),
('Asli_atau_AI_1', 2, 'ai', array['tangan','latar'],
 'Lihat tangan yang memegang telur: jari-jarinya buram dan seperti menyatu dengan telur. Ikon di layar monitor juga cuma gumpalan warna, tidak ada satu pun yang berbentuk jelas. Kamera asli akan menangkap jari dan isi layar dengan bentuk yang tegas.',
 'AI. Jari yang memegang telur buram dan menyatu, dan ikon di layar hanya gumpalan warna tanpa bentuk.',
 'Wikimedia Commons, file oleh MrAlanKoh, dibuat dengan DALL-E 2. Domain publik. Pojok kanan bawah dipotong untuk menutup tanda air DALL-E.'),
('Asli_atau_AI_1', 3, 'ai', array['tangan'],
 'Lihat pojok kanan atas: ada sepatu anak dan sebuah tangan yang menggenggam leher kuda, tapi tidak ada badannya. Tidak mungkin ada orang duduk di posisi itu, di depan dada kuda. AI sering menempelkan potongan tangan atau kaki yang tidak tersambung ke tubuh mana pun. Anak, kuda, dan cahaya sorenya sendiri terlihat meyakinkan.',
 'AI. Di kanan atas ada sepatu dan tangan anak yang menempel di leher kuda tanpa badan.',
 'StockCake, "Child Meets Horse", gambar buatan AI. Lisensi CC0.'),
('Asli_atau_AI_1', 4, 'ai', array['teks'],
 'Wajah, rambut, dan cahayanya sangat meyakinkan, jadi soal ini lebih sulit. Tapi lihat kotak di rak kiri: tulisan di bagian atas kotak hanya huruf acak, labelnya terbaca "QUINO" yang terpotong aneh, dan tabel gizinya cuma garis-garis yang tidak terbaca. Kemasan asli di dapur selalu punya tulisan yang bisa dibaca.',
 'AI. Tulisan di kotak kemasan tidak terbaca: huruf acak di atas kotak dan tabel gizi yang cuma garis.',
 'Wikimedia Commons, "Cheeky Cookie.png", dibuat dengan Gemini 2.5 Flash. Domain publik.');
