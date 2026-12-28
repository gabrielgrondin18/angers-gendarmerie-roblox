# Gendarmerie Angers — Roblox Studio

Batiment complet : accueil, 4 bureaux, audition, 3 cellules, garage vehicules, parking, enseigne GENDARMERIE, drapeau, eclairage.

## Methode 1 (la plus simple, 1 seule ligne)
La barre de commande de Studio n'accepte pas un long script sur plusieurs lignes, c'est pour ca que coller tout le fichier ne marchait pas. Colle seulement cette ligne :

1. Ouvre ta map Angers dans Roblox Studio.
2. Accueil > Parametres du jeu > Securite > coche Autoriser les requetes HTTP (Allow HTTP Requests), puis Enregistrer.
3. Affichage (View) > Barre de commande (Command Bar).
4. Colle cette ligne entiere dans la barre de commande et Entree :

loadstring(game:HttpGet('https://raw.githubusercontent.com/gabrielgrondin18/angers-gendarmerie-roblox/main/gendarmerie-angers.lua'))()

5. Le modele Gendarmerie_Angers apparait dans Workspace. Deplace-le avec l'outil Deplacer a l'endroit voulu, tourne-le si besoin, puis enregistre ta map.

## Methode 2 (sans HTTP, avec un Script)
1. Dans l'Explorateur (Explorer), survole ServerScriptService, clique + et ajoute un Script.
2. Ouvre le Script, efface tout, colle tout le contenu de gendarmerie-angers.lua.
3. Clique Play (lecture). La gendarmerie se construit. Dans Workspace, clique droit sur Gendarmerie_Angers > Copier.
4. Clique Stop. Dans Workspace, clique droit > Coller dans (Paste Into). Deplace le modele et enregistre. Supprime ensuite le Script de ServerScriptService pour ne pas reconstruire a chaque partie.

Relancer le script remplace l'ancienne gendarmerie au lieu d'en creer deux.
