# Contrôles par CS

| CS | Badge contrôlé par | Avant le script |
|---|---|---|
| Coupe, Éclate-Roc, Force | script ROM | rien |
| Surf, Cascade | `Field.rseWaterScript` | Surf : `partyMoveUser` |
| Plongée | `dive.lua` | rien |

# Flux de Coupe (moteur v0.4.10, f857204b)

Appui sur A -> `field.lua` (Ruby : `fieldMoveScripts`, script de la ROM)
-> `S_CuttableTree` (pokeruby) : badge 1, puis `checkpartymove MOVE_CUT`
-> `scripting/ops_a.lua` : écrit VAR_RESULT (0..5, ou 6) et 0x8004 (espèce), sans hook d'attaque
-> question Oui/Non -> `FLDEFF_USE_CUT_ON_TREE` (`fldeff_misc.lua`) -> l'arbre disparaît.

Point d'accroche : `script.command` (enveloppe toutes les commandes ; le mod ne réagit qu'à `checkpartymove`).

Mêmes commandes dans les scripts d'Éclate-Roc, Force, Surf, Cascade et Plongée.
Vol et Flash partent du menu Pokémon (`ui.party.submenu`).
