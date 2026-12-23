# CodaQuiz

Short quizzes for practicing how to check AI output. The quizzes are in Indonesian.

Live site: https://serdadoe.github.io/codaquiz/

## How it works

Every quiz follows the same flow. You type a name, then answer the questions one at a time. The timer for a question starts when it appears and stops when you press Cek jawaban (check answer).

Each answer needs a written reason of at least 10 characters. The reason stays in your browser and is never sent. After you check, the page shows the answer key, an explanation, tips on what to improve, and your reason next to a sample reason.

You can go back with "Soal sebelumnya" (previous question) to look at earlier questions. They are read-only, and the timer for your current question pauses while you look.

The result screen shows your score, your time, a breakdown by type with tips for each one, and buttons to copy your result for a group chat, start again, open the leaderboard, or go back to all quizzes.

Each quiz has its own leaderboard, ranked by score, with ties broken by time. The table scrolls inside its own box, so the page stays short. Every page has a light and dark switch, and your choice is remembered on that device.

## Quiz types

### Domba Nyasar

Each question shows a prompt and an AI response that has mistakes in it. You tap the parts you think are wrong, then write your reason.

The mistakes fall into five types: Fakta (fact), Kriteria (criteria), Aturan prompt (prompt rules), Hitungan (calculation), and Sumber (source). The result screen shows mistakes found, wrong taps and mistakes missed. Tap a type to see what it means, an example, and how to check for it.

Your score is the number of mistakes you found minus your wrong taps, and it never goes below 0.

Keys and results use `quiz_key`, `quiz_submit` and the `quiz_results` table. The SQL that creates them is not in this repo. From #3 on, each quiz's keys are in `sql/`, such as `sql/domba-nyasar-3.sql`.

### A vs B

Each question shows a prompt and two AI responses. You pick the better one, then pick the main reason the other one loses, using the same five mistake types as Domba Nyasar.

You get 1 point for the right response and 1 more if the main reason is also right, so each question is worth 2 points. After you check, the problem in the losing response is marked in red.

A vs B uses its own key table and results table, with the functions `ab_key` and `ab_submit`. The SQL is in `sql/a-vs-b-1.sql`. Run it once in the Supabase SQL editor before the quiz goes live.

### Asli atau AI?

Each question shows one image. You decide whether it is a real photo (Asli) or made by AI, then tick the areas that prove it. You can tick more than one: Tangan & tubuh (hands and body), Teks & simbol (text and symbols), Cahaya & bayangan (light and shadow), or Latar & pola (background and patterns).

The question changes with your decision. After AI, it asks where the flaw is. After Asli, it asks which parts show the photo is real.

You get 1 point for the right decision and 1 more for each area you ticked that is in the key. A question's key has 1 or 2 areas, so it is worth 2 or 3 points. One wrong area means no evidence points for that question.

Tap the image to open it full screen. You can zoom with the mouse wheel, a pinch, a double-tap, or the + and − buttons, and drag to move around.

The images come from Wikimedia Commons (real photos and some AI images) and StockCake (AI images only) and are public domain or CC0. Each quiz keeps them in its `img/` folder with plain names: `qN.jpg` at 800px and `qN-big.jpg` up to 1600px for the zoom view. The names don't give the answer away, and the image source is shown only after you check.

Keys live in `aa_keys` with the functions `aa_key` and `aa_submit`. Results go into the same `ab_results` table as A vs B. The SQL is in `sql/asli-atau-ai-1.sql`. Run it once, after `sql/a-vs-b-1.sql`.

## Quizzes

- [Domba Nyasar #1](https://serdadoe.github.io/codaquiz/domba-nyasar-1/): 3 questions
- [Domba Nyasar #2](https://serdadoe.github.io/codaquiz/domba-nyasar-2/): 5 questions
- [A vs B #1](https://serdadoe.github.io/codaquiz/a-vs-b-1/): 5 questions (1 easy, 2 medium, 2 hard), live 15 December 2026
- [Asli atau AI? #1](https://serdadoe.github.io/codaquiz/asli-atau-ai-1/): 5 questions (3 easy, 2 medium), live 18 December 2026
- [Domba Nyasar #3](https://serdadoe.github.io/codaquiz/domba-nyasar-3/): 5 questions (2 medium, 3 hard), live 24 December 2026, 07:00 WIB
- [A vs B #2](https://serdadoe.github.io/codaquiz/a-vs-b-2/): 5 questions (2 medium, 3 hard), live 24 December 2026, 07:00 WIB

The home page lists every quiz, newest first, and marks the latest ones "Baru" (new). A quiz stays hidden until its live date and time (`date` and `jam` in `index.html`, in WIB), and its page won't start before then (`OPEN_AT`). Add `?pratinjau` to its address to try it early without saving a result.

## How it's built

The site is static HTML on GitHub Pages. The home page is `index.html`, and each quiz is a folder with its own `index.html`, such as `domba-nyasar-1/`.

Supabase stores the leaderboard and the answer keys. The keys are not in the page. The page asks for one question's key at a time through a database function. A second function scores the result on the server and saves it. Direct writes to the results tables are blocked.

## Limits

This is casual practice, not a secure exam. Someone who calls the database functions by hand can still read the keys or send a made-up score. The time comes from the browser, and anyone can use any name on the leaderboard.
