# PC Gaby Auto Service - v3 connexion seule

## Ce qui a change (v3)
- Fenetre 520x520 **connexion seule**, mention **v3 connexion seule** en bas : si tu vois v2, relance l'installation ci-dessous.
- Correctif 405 : le POST arrivait bien a Apps Script (doPost s'executait), mais Roblox ne recuperait pas le JSON apres la redirection 302 de Google vers script.googleusercontent.com (405). Maintenant le serveur envoie un **ticket aleatoire** dans le POST, Apps Script garde le resultat sous ce ticket 2 minutes, et Roblox le recupere en GET. Le code d'acces reste uniquement dans le corps du POST, jamais en URL ni log ; seul le ticket va en GET.
- Diagnostic : en cas d'echec, le statut affiche le code HTTP du POST et du GET ticket.
- Cote Apps Script : **Roblox.gs** doPost + resultat par ticket, deploiement existant **version 63**, meme lien /exec. Rien a faire cote Apps Script.
- L'installateur enleve toujours les anciens scripts Gaby copies a la main et annonce chaque retrait dans la Sortie.

## Fais exactement ca dans Roblox Studio
1. **Arrete le Play** si un test tourne (bouton Stop).
2. Affiche la barre de commande : onglet **Affichage > Barre de commande** (View > Command Bar), et la **Sortie** (Affichage > Sortie).
3. Colle cette **une seule ligne** dans la barre de commande et appuie sur **Entree** :

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/gabrielgrondin18/angers-gendarmerie-roblox/main/pc-gaby-install.lua"))()
```

4. Dans la **Sortie**, verifie `[PC Gaby] INSTALLE v3 connexion seule ! ...`.
5. **Publie** le jeu : Fichier > Publier sur Roblox.
6. Reteste : team **GA | Garagiste**, clique l'ecran du PC ou appuie sur **E**. La fenetre doit montrer **v3 connexion seule** en bas, sans champ demande. Le statut doit commencer par `[v3 connexion seule]` suivi du message Apps Script (connexion reussie ou identifiants incorrects), plus de 405.
7. Si le statut dit HTTP desactive : Accueil > Parametres du jeu > Securite > **Autoriser les requetes HTTP**, puis republie.
