# notatki

Prosta wspólna lista zakupów ("zakupy na sylwestra 2026/2027") - statyczna strona + Supabase.

## Konfiguracja

1. Utwórz projekt w Supabase (np. "rozne").
2. W SQL Editor uruchom `supabase/setup.sql`.
3. W `index.html` podmień `SUPABASE_URL` i `SUPABASE_KEY` (Project URL i klucz publishable/anon).
4. Włącz GitHub Pages (Settings -> Pages -> branch `main`, katalog `/`).

Listę wskazuje parametr w adresie: `?lista=nazwa` (domyślnie `sylwester`). Nieistniejąca lista tworzy się automatycznie.
