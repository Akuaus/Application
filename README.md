# Orbite

Un jeu d'arcade mobile à une seule touche.

Votre point doré tourne autour d'une planète sur deux orbites. **Touchez l'écran** pour sauter d'une orbite à l'autre :

- évitez les **arcs rouges** : un contact et la partie est finie ;
- attrapez les **éclats bleus** : chaque éclat pris d'affilée augmente le combo (+1, +2, +3…). En rater un remet le combo à zéro ;
- chaque arc dépassé rapporte 1 point ;
- tous les 20 points, vous passez un **palier** : la vitesse augmente et de nouveaux obstacles apparaissent (arcs longs, puis arcs qui oscillent).

Le record est enregistré sur l'appareil.

## Jouer

Le jeu est une page web autonome, sans dépendance ni compilation.

- **En local** : ouvrez `index.html` dans un navigateur, ou lancez un petit serveur :
  ```sh
  python3 -m http.server 8000
  ```
  puis ouvrez http://localhost:8000 (sur votre téléphone : l'adresse IP de l'ordinateur à la place de `localhost`).
- **En ligne** : activez GitHub Pages (Settings → Pages → branche `main`, dossier `/`). Le jeu sera disponible à `https://<utilisateur>.github.io/application/`.

Sur téléphone, utilisez « Ajouter à l'écran d'accueil » : le jeu s'installe comme une application, en plein écran, et fonctionne hors ligne.

## Commandes

| Action | Mobile | Ordinateur |
| --- | --- | --- |
| Changer d'orbite / jouer | toucher l'écran | clic, Espace, Entrée, ↑ ou ↓ |
| Couper le son | bouton en haut à droite | idem |

## Fichiers

- `index.html` : le jeu complet (canvas, sons générés avec Web Audio, aucune image externe)
- `manifest.webmanifest`, `icon.svg` : installation sur l'écran d'accueil
- `sw.js` : cache hors ligne
