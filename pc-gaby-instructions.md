# PC Gaby Auto Service - v2 connexion seule

## Ce qui a change (v2)
- Fenetre 520x520 **connexion seule** : plus de champ « Demande », plus de bouton ENVOYER LA DEMANDE. Mention **v2 connexion seule** en bas de la fenetre : si tu ne la vois pas, c'est l'ancienne version.
- L'installateur enleve aussi les anciens scripts Gaby copies a la main sous d'autres noms (ServerScriptService, StarterPlayerScripts, StarterGui, ServerStorage) et annonce chaque retrait dans la Sortie.
- L'envoi suit la redirection Google (302 vers script.googleusercontent.com). Les messages distinguent : HTTP desactive, Apps Script injoignable, reponse recue, reponse pas en JSON (doPost absent/deploiement pas a jour). Le code d'acces reste dans le corps du POST, jamais dans une URL ni un log.
- Cote Apps Script : fichier **Roblox.gs** avec `doPost` (team GA | Garagiste exigee, verification `connexionWeb` existante), deploiement existant mis a jour en **version 61**, meme lien /exec. Rien a rajouter cote Apps Script.

## Fais exactement ca dans Roblox Studio
1. **Arrete le Play** si un test tourne (bouton Stop), sinon l'ancienne fenetre reste affichee.
2. Affiche la barre de commande : onglet **Affichage > Barre de commande** (View > Command Bar), et la **Sortie** (Affichage > Sortie).
3. Colle cette **une seule ligne** dans la barre de commande et appuie sur **Entree** :

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/gabrielgrondin18/angers-gendarmerie-roblox/main/pc-gaby-install.lua"))()
```

4. Dans la **Sortie**, verifie : les lignes `[PC Gaby] v2 : enleve ...` (anciens scripts retires), puis `[PC Gaby] INSTALLE v2 connexion seule ! ...` et l'etat des requetes HTTP.
5. **Publie** le jeu : Fichier > Publier sur Roblox.
6. Reteste : team **GA | Garagiste**, clique l'ecran du PC ou appuie sur **E**. La fenetre doit montrer **v2 connexion seule** en bas, sans champ demande. Connecte-toi : le statut commence par `[v2 connexion seule]`.
7. Si le statut dit HTTP desactive : Accueil > Parametres du jeu > Securite > **Autoriser les requetes HTTP**, puis republie.
