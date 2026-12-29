# PC Gaby Auto Service - v4 accueil site

## Ce qui a change (v4)
- Apres connexion reussie, la fenetre ouvre **l'accueil comme le site** : nom/poste/role de l'employe, rubriques Facturer, Clients, Location, Achat vehicule, Fiche client, Archives, Nouveau devis, Tableau de bord, Employes, Designations, et bouton Se deconnecter. Mention **v4 accueil site** en bas.
- Ecrans branches en vrai (lecture, session obligatoire) : **Clients, Location, Achat vehicule (vehicules), Archives, Nouveau devis (liste devis), Tableau de bord**. Les donnees viennent des memes fonctions que le site, via le ticket resultat v3 ; la session temporaire est liee a l'employe, le code d'acces n'est jamais renvoye ni journalise.
- Ecrans en cours (message clair dans la fenetre, pas de bouton mort) : **Facturer, Fiche client, Employes, Designations** — formulaires complets a recreer dans une prochaine version, utilise le site pour ceux-la.
- Cote Apps Script : Roblox.gs v4 (session + ecrans), deploiement existant **version 65**, meme lien /exec. Rien a faire cote Apps Script.

## Fais exactement ca dans Roblox Studio
1. **Arrete le Play** si un test tourne (bouton Stop).
2. Affiche la barre de commande : onglet **Affichage > Barre de commande** (View > Command Bar), et la **Sortie** (Affichage > Sortie).
3. Colle cette **une seule ligne** dans la barre de commande et appuie sur **Entree** :

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/gabrielgrondin18/angers-gendarmerie-roblox/main/pc-gaby-install.lua"))()
```

4. Dans la **Sortie**, verifie `[PC Gaby] INSTALLE v4 accueil site ! ...`.
5. **Publie** le jeu : Fichier > Publier sur Roblox.
6. Reteste : team **GA | Garagiste**, clique l'ecran du PC ou appuie sur **E**, connecte-toi. La fenetre doit montrer **v4 accueil site** en bas, puis ouvrir l'**Accueil** avec ton nom et les rubriques comme le site. Clique par exemple **Tableau de bord** ou **Clients** : les donnees du site s'affichent dans la zone blanche defilante.
7. Si le statut dit HTTP desactive : Accueil > Parametres du jeu > Securite > **Autoriser les requetes HTTP**, puis republie.
