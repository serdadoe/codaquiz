# CodaQuiz

Short quizzes for practicing how to check AI answers. The quizzes are in Indonesian.

Live site: https://serdadoe.github.io/codaquiz/

## How it works

Each question shows an instruction and an AI answer that has mistakes in it. You tap the parts you think are wrong, write a short reason if you want, and check your answer.

The mistakes fall into five types: fact, criteria, instruction, calculation, and source.

Your score is the number of mistakes you found minus the number of wrong taps, never below 0. Ties are ranked by time. Each quiz has its own leaderboard.

## Quizzes

- [Domba Nyasar #1](https://serdadoe.github.io/codaquiz/domba-nyasar-1/): 3 questions
- [Domba Nyasar #2](https://serdadoe.github.io/codaquiz/domba-nyasar-2/): 5 questions

The home page lists every quiz, newest first, and marks the latest one NEW.

## How it's built

The site is static HTML on GitHub Pages. The home page is `index.html`, and each quiz is a folder with its own `index.html`, such as `domba-nyasar-1/`.

Supabase stores the leaderboard and the answer keys. The keys are not in the page. The page asks for one question's key at a time through a database function. A second function scores the result on the server and saves it. Direct writes to the results table are blocked.

## Limits

This is casual practice, not a secure exam. Someone who calls the database functions by hand can still read the keys or send a made-up score. The time comes from the browser, and anyone can use any name on the leaderboard.
