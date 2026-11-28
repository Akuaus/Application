# Le Sceau de Brumeval

Aventure narrative fantasy en 2D (Godot 4.3+) : exploration, dialogues à choix, trois fins.

## Lancer
Ouvrir Godot 4 → *Importer* → choisir `project.godot` → F5.

## Contrôles
- Se déplacer : ZQSD (AZERTY) / WASD (QWERTY) / flèches
- Interagir, valider : E ou Espace — choisir : flèches haut/bas ou souris

## Structure
- `scripts/dialogues.gd` — toute l'histoire (nœuds, choix, conditions, fins)
- `scripts/main.gd` — carte ASCII (`MAP`) et placement des personnages (`ENTITIES`)
- `scripts/game_state.gd` — drapeaux, inventaire, objectifs (autoload)
- `scripts/dialogue_box.gd`, `hud.gd` — interface
- `scripts/player.gd`, `interactable.gd`, `map_view.gd`, `fog.gd` — rendu et jeu

Tous les graphismes sont dessinés en code : remplacez-les par des sprites quand vous voulez.

## Histoire (sans spoiler majeur)
Parlez à Maëlle sur la place du village pour recevoir la lanterne, puis retrouvez les trois éclats du Sceau :
Tobin le forgeron, Lise (dont le chat s'est perdu dans la forêt à l'ouest) et le Gardien des ruines au nord-ouest.
Ce que vous apprendrez près du lac et dans les ruines débloque d'autres choix à l'autel du sanctuaire (nord-est).
