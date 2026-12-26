# Changelog

## 1.1.0-alpha.2
- Validé en jeu (0.4.10) : Coupe, Éclate-Roc, Surf, Force.
- Problème observé : rocher impossible à pousser, disparu après désactivation puis réactivation des mods (cause non identifiée).
- Ajout d'Éclate-Roc, Force, Surf, Cascade et Plongée.
- Nouveau hook `fieldmove.eligibility` (CS + badge) : nécessaire pour lancer Surf.

## 1.1.0-alpha.1
- Prototype Coupe (arbres) via `script.command` / `checkpartymove`.
- La CS dans le sac est désormais exigée, en plus du badge.
- Retrait de l'ancien hook `fieldmove.eligibility` : il n'atteignait pas les scripts de la ROM et ignorait la CS.
- `game_version` corrigé (la 1.0.0 était refusée par le moteur 0.4.x).
- Permission `engine_internals` déclarée.

## 1.0.0
- Première version (hook `fieldmove.eligibility` seul).
