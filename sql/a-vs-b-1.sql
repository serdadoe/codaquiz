-- CodaQuiz: A vs B #1
-- Run once in the Supabase SQL editor (project sjdnsotagpulopfzfvvf).
-- Creates the A vs B answer keys, a results table, and two functions the page calls.
-- Safe to run again: it replaces the keys for A_vs_B_1 and keeps existing results.

-- 1. Answer keys. No policies, so the public key cannot read this table directly.
create table if not exists public.ab_keys (
  quiz  text not null,
  q     int  not null,
  win   text not null check (win in ('A','B')),
  cat   text not null check (cat in ('fakta','kriteria','instruksi','hitungan','sumber')),
  bad   text not null,   -- exact text in the losing response to highlight
  why   text not null,
  model text not null,   -- sample reason
  primary key (quiz, q)
);
alter table public.ab_keys enable row level security;
revoke all on public.ab_keys from anon, authenticated;

-- 2. Results. Anyone can read the leaderboard; nobody can write directly.
create table if not exists public.ab_results (
  id          bigint generated always as identity primary key,
  quiz_name   text not null,
  player_name text not null,
  score       int  not null,
  picks_ok    int  not null,
  reasons_ok  int  not null,
  total       int  not null,
  time_ms     int  not null,
  created_at  timestamptz not null default now()
);
alter table public.ab_results enable row level security;
revoke all on public.ab_results from anon, authenticated;
grant select on public.ab_results to anon, authenticated;
drop policy if exists ab_results_read on public.ab_results;
create policy ab_results_read on public.ab_results for select to anon, authenticated using (true);
create index if not exists ab_results_quiz_idx on public.ab_results (quiz_name, score desc, time_ms);

-- 3. One question's key, asked for after the player checks that question.
create or replace function public.ab_key(p_quiz text, p_q int)
returns json language sql stable security definer set search_path = public as $$
  select json_build_object('win', win, 'cat', cat, 'bad', bad, 'why', why, 'model', model)
  from public.ab_keys where quiz = p_quiz and q = p_q;
$$;

-- 4. Score on the server and save. 1 point for the right response,
--    +1 for the right main reason (only when the response is right).
create or replace function public.ab_submit(p_quiz text, p_name text, p_picks text[], p_cats text[], p_time_ms int)
returns json language plpgsql volatile security definer set search_path = public as $$
declare
  n int; k record; s int := 0; po int := 0; ro int := 0; nm text;
begin
  nm := left(btrim(regexp_replace(coalesce(p_name, ''), '\s+', ' ', 'g')), 40);
  if nm = '' then raise exception 'name required'; end if;
  select count(*) into n from public.ab_keys where quiz = p_quiz;
  if n = 0 then raise exception 'unknown quiz'; end if;
  if coalesce(array_length(p_picks, 1), 0) <> n or coalesce(array_length(p_cats, 1), 0) <> n then
    raise exception 'wrong number of answers';
  end if;
  if p_time_ms is null or p_time_ms < 0 or p_time_ms > 86400000 then raise exception 'bad time'; end if;
  for k in select q, win, cat from public.ab_keys where quiz = p_quiz order by q loop
    if p_picks[k.q + 1] = k.win then
      s := s + 1; po := po + 1;
      if p_cats[k.q + 1] = k.cat then s := s + 1; ro := ro + 1; end if;
    end if;
  end loop;
  insert into public.ab_results (quiz_name, player_name, score, picks_ok, reasons_ok, total, time_ms)
  values (p_quiz, nm, s, po, ro, n * 2, p_time_ms);
  return json_build_object('score', s, 'picks_ok', po, 'reasons_ok', ro, 'total', n * 2);
end;
$$;

revoke all on function public.ab_key(text, int) from public;
revoke all on function public.ab_submit(text, text, text[], text[], int) from public;
grant execute on function public.ab_key(text, int) to anon, authenticated;
grant execute on function public.ab_submit(text, text, text[], text[], int) to anon, authenticated;

-- 5. Keys for A vs B #1 (q starts at 0).
delete from public.ab_keys where quiz = 'A_vs_B_1';
insert into public.ab_keys (quiz, q, win, cat, bad, why, model) values
('A_vs_B_1', 0, 'B', 'fakta',
 'Ibu kota Jepang adalah Kyoto',
 'Ibu kota Jepang adalah Tokyo. Kyoto memang terkenal dengan kuil-kuilnya dan dulu pernah menjadi ibu kota, tapi sekarang bukan. Respon A lebih panjang dan indah, tetapi klaim utamanya salah.',
 'B lebih baik. A menyebut Kyoto sebagai ibu kota Jepang, padahal ibu kotanya Tokyo. Kalimat A lebih indah, tapi faktanya salah.'),
('A_vs_B_1', 1, 'A', 'instruksi',
 '3. Gunakan lampu LED karena lebih hemat energi dan lebih awet dibanding lampu pijar biasa.',
 'Tip nomor 3 di Respon B berisi 14 kata, padahal prompt membatasi maksimal 8 kata per tip. Isinya benar dan lebih informatif, tetapi melanggar aturan prompt. Respon A memenuhi semua batasan.',
 'A lebih baik. Tip 3 di B panjangnya 14 kata, melebihi batas 8 kata per tip. Penjelasan tambahan di B tidak menebus pelanggaran aturan prompt.'),
('A_vs_B_1', 2, 'A', 'hitungan',
 'diskon 20% dikurangi PPN 11% sama dengan potongan bersih 9%',
 'Diskon dan PPN tidak bisa digabung menjadi potongan 9%, karena PPN dihitung dari harga setelah diskon (Rp120.000), bukan dari Rp150.000. Yang benar: Rp120.000 + Rp13.200 = Rp133.200. Cara cepat di B terlihat praktis, tetapi hasilnya lebih mahal Rp3.300.',
 'A lebih baik. B menggabungkan diskon 20% dan PPN 11% menjadi potongan 9% dari harga awal, padahal PPN dihitung dari Rp120.000. Hasil B Rp136.500 salah; yang benar Rp133.200.'),
('A_vs_B_1', 3, 'B', 'sumber',
 'setiap peserta yang mendaftar akan mendapat sertifikat',
 'Teks sumber menyebut sertifikat hanya diberikan kepada peserta yang hadir penuh. Respon A mengubah syarat itu menjadi "setiap peserta yang mendaftar". Detail lain di A sudah sesuai dan tulisannya rapi, jadi satu syarat yang berubah ini mudah terlewat.',
 'B lebih baik. A menulis semua pendaftar mendapat sertifikat, padahal sumber mensyaratkan hadir penuh. Detail lain di A benar, tapi syarat yang berubah bisa menyesatkan pembaca grup.'),
('A_vs_B_1', 4, 'B', 'kriteria',
 '3. Hiu paus – bisa tumbuh hingga sekitar 12 meter dan sering terlihat di Teluk Saleh, Sumbawa.',
 'Hiu paus adalah ikan, bukan mamalia, walaupun namanya mengandung kata "paus". Fakta yang ditulis tentang ukurannya dan Teluk Saleh benar, jadi masalahnya bukan fakta yang keliru, melainkan item ini tidak memenuhi kriteria "mamalia laut".',
 'B lebih baik. Item 3 di A, hiu paus, adalah ikan, jadi tidak memenuhi kriteria mamalia laut. Fakta tentang hiu paus benar, tapi itemnya salah pilih.');
