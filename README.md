# CodaQuiz

Short quizzes for practicing how to check AI responses. The quizzes are in Indonesian.

Live site: https://serdadoe.github.io/codaquiz/

## How it works

Each question shows a prompt and an AI response that has mistakes in it. You tap the parts you think are wrong, write a reason (at least 10 characters), and check your answer. The reason stays in your browser. After you check, it is shown next to a sample reason.

The mistakes fall into five types: Fakta (fact), Kriteria (criteria), Aturan prompt (prompt rules), Hitungan (calculation), and Sumber (source).

The result screen shows your score and a short verdict, then details (time, mistakes found, wrong taps, mistakes missed), then your results by mistake type. Tap a type to see what it means, an example, and how to check for it.

Your score is the number of mistakes you found minus the number of wrong taps, never below 0. Ties are ranked by time. Each quiz has its own leaderboard.

## A vs B quizzes

Each question shows a prompt and two AI responses. You pick the better one, pick the main reason the other one loses (one of the five mistake types), and write a reason. You get 1 point for the right response and 1 more if the main reason is also right, so 2 points per question. After you check, the losing response's problem is marked in red.

A vs B quizzes use their own key table, results table and functions (`ab_key`, `ab_submit`). The SQL is in `sql/a-vs-b-1.sql`; run it once in the Supabase SQL editor before the quiz goes live.

## Asli atau AI? quizzes

Each question shows one image. You decide whether it is a real photo (Asli) or AI-made, then tick the clue areas that prove it (one or more): Tangan & tubuh, Teks & simbol, Cahaya & bayangan, or Latar & pola. The clue question changes with your decision: after AI it asks where the flaw is, after Asli it asks which parts show the photo is real. You get 1 point for the right decision and 1 more if every area you ticked is one of the key's areas (1 or 2 per image). One wrong area means no clue point. Tapping the image opens a full-screen view that zooms with the mouse wheel, pinch, double-tap or the + and − buttons.

Images come from Wikimedia Commons and are public domain or CC0. They are saved in each quiz's `img/` folder with neutral names (`qN.jpg` at 800px, plus `qN-big.jpg` up to 1600px for the zoom view), so the file name gives nothing away, and the source is shown only after checking. Keys live in `aa_keys` with the functions `aa_key` and `aa_submit`; results share the `ab_results` table. The SQL is in `sql/asli-atau-ai-1.sql`; run it once after `sql/a-vs-b-1.sql`.

## Quizzes

- [Domba Nyasar #1](https://serdadoe.github.io/codaquiz/domba-nyasar-1/): 3 questions
- [Domba Nyasar #2](https://serdadoe.github.io/codaquiz/domba-nyasar-2/): 5 questions
- [A vs B #1](https://serdadoe.github.io/codaquiz/a-vs-b-1/): 5 questions (1 easy, 2 medium, 2 hard), live 15 December 2026
- [Asli atau AI? #1](https://serdadoe.github.io/codaquiz/asli-atau-ai-1/): 5 questions (3 easy, 2 medium), live 17 December 2026

The home page lists every quiz, newest first, and marks the latest one "Baru" (new).

## How it's built

The site is static HTML on GitHub Pages. The home page is `index.html`, and each quiz is a folder with its own `index.html`, such as `domba-nyasar-1/`.

Supabase stores the leaderboard and the answer keys. The keys are not in the page. The page asks for one question's key at a time through a database function. A second function scores the result on the server and saves it. Direct writes to the results table are blocked.

## Limits

This is casual practice, not a secure exam. Someone who calls the database functions by hand can still read the keys or send a made-up score. The time comes from the browser, and anyone can use any name on the leaderboard.
