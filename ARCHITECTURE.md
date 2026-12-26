# Architecture

- `main.lua` : charge les modules et branche les hooks.
- `src/rules.lua` : règles pures (table des CS, choix du représentant).
- `src/adapters.lua` : seul fichier qui lit les modules internes du moteur.
- `src/hooks_script.lua` : interactions sur la carte.
- `src/hooks_eligibility.lua` : contrôles faits par le moteur avant un script (Surf).
- `src/hooks_menu.lua` : prévu, pas encore écrit.

Règle : si un Pokémon connaît la capacité, le jeu garde son comportement. Sinon, avec CS + badge,
le premier Pokémon qui n'est pas un œuf est désigné. En cas d'erreur du hook, le résultat d'origine est conservé.
