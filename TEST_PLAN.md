# Plan de test

Automatisé (sans ROM), depuis une copie de gen1recomp v0.4.10 :
`MOD_DIR=/chemin/du/mod luajit /chemin/du/mod/tests/hm_field_use_ruby_test.lua`

État en jeu (gen1recomp 0.4.10) :
- Validé : Coupe, Éclate-Roc, Surf, Force.
- À tester : Cascade, Plongée (descente et remontée).
- À tester : refus sans le badge ou sans la CS (vérifié en automatisé seulement).

En jeu (aucun Pokémon de l'équipe ne connaît Coupe) :
1. Badge Roche + CS01 : A sur un arbre, Oui -> le nom du 1er Pokémon s'affiche, l'arbre disparaît.
2. Badge Roche sans CS01 : refus.
3. Un Pokémon connaît Coupe : comportement habituel.
4. Œuf en tête d'équipe : c'est le Pokémon suivant qui est désigné.
