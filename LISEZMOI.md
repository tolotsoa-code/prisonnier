# Projet d'exploration carcérale (Godot 4)

Le projet conserve l'architecture du projet de départ du cours (carte, lieux,
déplacements, dialogues, état global, transitions et minijeux). Il comprend
trois missions jouables : récupérer la clé de sa cellule, rapporter un badge
spécial depuis l'ancienne réserve, puis atteindre la sortie de la prison.

## Démarrage

1. Installer **Godot 4.3 ou plus récent** (version standard, sans .NET) : https://godotengine.org/download
2. Dans le gestionnaire de projets : **Importer**, puis choisir le fichier `project.godot`.
3. Lancer le jeu avec **F5**. Lancer la scène ouverte seule avec **F6**.

Si Godot propose de convertir le projet vers une version plus récente, acceptez.

## Touches

| Action | Touches |
|---|---|
| Se déplacer | Flèches ou ZQSD |
| Parler, agir, passer un dialogue | E, Espace ou Entrée |
| Défi de timing et parcours du badge | E, Espace ou Entrée |

## Organisation des dossiers

| Dossier ou fichier | Rôle |
|---|---|
| `scenes/carte.tscn` | Carte centrale : cour, bloc B et bloc C déverrouillés selon la progression |
| `scenes/cour.tscn` | Cour de prison, prisonnier et borne du défi de la clé |
| `scenes/minijeux/cellule_cle.tscn` | Défi de timing dans la cellule |
| `scenes/bloc_b.tscn` | Rencontre avec le deuxième prisonnier et borne du défi du badge |
| `scenes/minijeux/badge_reserve.tscn` | Parcours d'exploration de la cellule à la réserve |
| `scenes/minijeux/sortie_prison.tscn` | Défi final : cellule, couloir, cour et sortie |
| `scenes/menu_principal.tscn` | Menu affiché après la victoire finale |
| `scenes/joueur.tscn`, `pnj.tscn`, `sortie.tscn`, `borne.tscn` | Briques à instancier dans les lieux |
| `scenes/minijeux/` | Un minijeu = une scène autonome |
| `scripts/` | Le code (voir ci-dessous) |
| `dialogues/dialogues.json` | Tous les textes des dialogues |

## Première mission : récupérer la clé

1. Depuis la carte, approche-toi de « Cour — clé » et appuie sur E, Espace ou Entrée.
2. Parle au prisonnier dans la cour pour obtenir son conseil.
3. Active la borne « Défi de la clé ».
4. Dans la cellule, appuie sur E, Espace ou Entrée quand le message indique que le garde regarde ailleurs.
5. En cas d'échec, choisis « Recommencer ». Après la réussite, retourne à la cour puis à la carte.
6. Le bloc B est alors accessible depuis la carte.

## Deuxième mission : récupérer le badge

1. Dans le bloc B, parle au deuxième prisonnier.
2. Active la borne « Défi du badge » pour entrer dans le parcours.
3. Tu commences dans la troisième cellule. Approche-toi de sa porte et appuie sur E pour l'ouvrir avec la clé.
4. Traverse le couloir en surveillant le garde, puis ouvre avec la même clé la porte de la cellule latérale où se trouve le badge. Si le garde te voit, le défi échoue.
5. Récupère le badge avec E, puis retourne dans ta troisième cellule avant la fin du temps.
6. En cas d'échec, choisis « Recommencer ».
7. Après validation, le badge reste dans l'inventaire et le bloc C devient accessible depuis la carte.

## Troisième mission : sortir de la prison

1. Depuis la carte, approche-toi du bloc C et appuie sur E. La scène du défi démarre directement.
2. Ouvre la porte de cellule avec la clé.
3. Traverse le couloir puis la cour. Évite les cônes de vision rouges et utilise les zones vertes comme couvertures.
4. À la porte principale, appuie sur E pour utiliser le badge spécial.
5. Après la victoire, choisis « Menu principal ». En cas de détection, choisis « Réessayer ».

## Les briques de code

| Script | Rôle |
|---|---|
| `game_state.gd` (autoload GameState) | Mémoire du jeu : drapeaux, objets, résultats des minijeux, touches |
| `dialogue.gd` (autoload Dialogue) | Boîte de dialogue, lecture de `dialogues.json` |
| `transition.gd` (autoload Transition) | Changement de scène avec fondu |
| `lieu.gd` | Script commun à tous les lieux (murs, arrivée, minijeu, barre d'information) |
| `joueur.gd` | Déplacement et interaction |
| `interactif.gd`, `pnj.gd` | Objets et personnages avec lesquels on interagit |
| `sortie.gd` | Passage vers un autre lieu, éventuellement verrouillé |
| `minijeu.gd` | Classe de base des minijeux |
| `minijeu_tri.gd` | Minijeu modèle |

## Recettes

### Ajouter un lieu

1. Dupliquer `lieu_2_riviere.tscn` et renommer le fichier.
2. Dans l'Inspecteur de la racine, régler `nom_lieu` (unique), `titre`, `couleur_fond`, `dialogue_arrivee`, `minijeu_nom` (unique).
3. Ajouter une `Sortie` sur la carte (dupliquer `SortieRiviere`) et indiquer la nouvelle scène dans `destination`.
4. Ajouter un repère `Marker2D` sur la carte (par exemple `DepuisNouveauLieu`) et le nommer dans le `point_arrivee` de la sortie « Retour » du nouveau lieu.

### Ajouter un personnage

1. Instancier `pnj.tscn` dans le lieu (glisser la scène dans l'arbre).
2. Renseigner `nom_affiche`, `dialogue_id` et, si besoin, `dialogue_apres` avec `drapeau_apres`.
3. Écrire le dialogue dans `dialogues.json`.

### Écrire un dialogue

```json
"mon_dialogue": {
  "nom": "Rado",
  "lignes": ["Première réplique.", "Deuxième réplique."],
  "pose_drapeau": "a_parle_a_rado",
  "donne_objet": "Clé de bois"
}
```

Les clés `pose_drapeau` et `donne_objet` sont facultatives. Attention aux virgules : une virgule oubliée rend tout le fichier invalide (Godot affiche alors une erreur au lancement).

### Créer un minijeu

1. Créer une scène dont la racine est un `Node2D` et lui attacher un script qui commence par `extends Minijeu`.
2. Quand la partie est finie, appeler `terminer(reussi, score)`. Tout le reste (résultat, écran de fin, retour au lieu) est géré par la classe de base.
3. Dans le lieu, renseigner `minijeu_scene` (fichier de la scène) et `minijeu_nom` (nom unique).
4. Pour tester le minijeu seul, ouvrir sa scène et appuyer sur **F6**.

Les projets de départ des genres (Esquive, Clicker, Runner) peuvent servir de modèles : il suffit d'y ajouter l'appel à `terminer(...)`.

### Verrouiller un passage

Sur une `Sortie`, renseigner `drapeau_requis`. Un minijeu réussi pose automatiquement le drapeau `minijeu_<nom>_reussi` (par exemple `minijeu_tri_marche_reussi`).

## Conventions de travail en équipe

- Une scène a un seul propriétaire à la fois.
- Un commit par tâche terminée, avec un message clair (« Ajout du dialogue de Soa »).
- Une version jouable à la fin de chaque séance.
- Ne pas renommer ni déplacer un fichier sans prévenir l'équipe : les chemins `res://...` sont utilisés dans les scènes.
- Le dossier `.godot/` n'est jamais versionné (déjà exclu par `.gitignore`).

## Pistes pour aller plus loin

- Remplacer les dessins (`_draw`) par des sprites : `Sprite2D` ou `AnimatedSprite2D`.
- Ajouter un écran titre et un écran de fin (le drapeau `fin_jeu` est posé à la fin de l'exemple).
- Compléter `retour_succes()` et `retour_echec()` dans les minijeux (tweens, sons, particules).
- Ajouter de la musique et des sons de pas, d'interaction et de transition.
- Passer à une caméra qui suit le joueur dans un lieu plus grand (nœud `Camera2D`).
