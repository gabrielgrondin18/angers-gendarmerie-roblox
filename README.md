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
## PC : cliquer l'ecran ouvre une fenetre dans le jeu (pc-ecran-fenetre.lua)

**Limite honnete : Roblox ne peut pas afficher une page web Apps Script dans le jeu** (par exemple la page de connexion Gaby Auto Service). Il n'y a pas de navigateur integre et les liens externes sont bloques dans une experience : on ne peut ni ouvrir le lien, ni se connecter a l'application web depuis Roblox.

L'alternative installee par `pc-ecran-fenetre.lua` : le joueur clique l'ecran du PC (ou touche E, ProximityPrompt), une **fenetre GUI Roblox s'ouvre dans le jeu** sans quitter la partie, son contenu est lu depuis Apps Script via HttpService (JSON/texte, pas HTML), et le formulaire nom + message de la fenetre est envoye a Apps Script en POST JSON.

1. Studio : Accueil > Parametres du jeu > Securite > coche **Autoriser les requetes HTTP**, Enregistrer.
2. Renomme la partie ecran de ton PC en `Ecran` (sinon le script cherche ecran/screen/monitor, et cree un PC de demonstration si rien n'est trouve).
3. Apps Script : utilise `apps-script-exemple.gs` (doGet `?format=json` renvoie `{titre, texte}`, doPost enregistre le formulaire dans un Sheet), deploie en Application Web (executer en tant que moi, acces Tout le monde). Ne mets jamais de code d'acces dans la reponse JSON.
4. Colle ton URL `/exec?format=json` dans `URL_APPS_SCRIPT` en haut de `pc-ecran-fenetre.lua` (le depot est public, le lien n'y est pas mis d'avance), puis dans la barre de commande de Studio :

   `loadstring(game:HttpGet('https://raw.githubusercontent.com/gabrielgrondin18/angers-gendarmerie-roblox/main/pc-ecran-fenetre.lua'))()`

5. Publie la map, approche-toi du PC et clique l'ecran.
