# Notes techniques

- Objets : CS01 = 339 (pokeruby `constants/items.h`) ; CS08 = 346.
- `script.command` : `next(ctx, op, row)` ; `ctx.vm` donne `store` et `ctx` du script.
- `Bag.has` a besoin de la table des objets extraite de la ROM ; les tests en installent une minimale.
- La CS doit être dans le sac.
- Force : la poussée (`player.lua`) dépend seulement du drapeau 0x829, pas de l'équipe. Un blocage observé
  une fois a disparu après désactivation puis réactivation des mods ; cause inconnue.
