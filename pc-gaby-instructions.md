# PC Gaby Auto Service - v5 clic ou touche E

## Pourquoi le clic ne faisait rien (v4)
- Le client autonome ne reconnaissait que les pieces nommees **ecran / screen / pc / ordinateur**. Ton modele s'appelle **pc garage** et ses pieces s'appellent sans doute **Part** : le clic etait donc ignore, sans aucun message.
- Le serveur autonome n'avait ni ClickDetector ni touche E, et l'installateur contenait une **autre copie** du serveur et du client : selon la facon d'installer, les deux moities ne se parlaient pas.
- En v5, une seule version : l'installateur telecharge `pc-gaby-serveur.lua` et `pc-gaby-client.lua` v5 depuis ce depot. L'ecran est reconnu par le **modele parent** (pc garage, EcranPC, screen, ordinateur...), le clic marche sur toutes les pieces du PC, la touche **E** pres du PC ouvre aussi, et si ta team n'est pas la bonne, un **message s'affiche en jeu** au lieu de rien. La team **GA | Garagiste** reste exigee et controlee cote serveur ; la connexion et l'accueil v4 sont inchanges. Aucun code employe n'est lu ni affiche dans la Sortie.

## Fais exactement ca dans Roblox Studio
1. **Arrete le Play** si un test tourne (bouton Stop). L'installateur v5 refuse de s'installer pendant un Play, car tout serait perdu a l'arret.
2. Affiche la barre de commande : onglet **Affichage > Barre de commande** (View > Command Bar), et la **Sortie** (Affichage > Sortie).
3. Colle cette **une seule ligne** dans la barre de commande et appuie sur **Entree** :

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/gabrielgrondin18/angers-gendarmerie-roblox/main/pc-gaby-install.lua"))()
```

4. Dans la **Sortie**, verifie `[PC Gaby] INSTALLE v5 : ...` et `[PC Gaby] v5 ecran trouve : ...`. Si tu vois encore INSTALLE v4, attends une minute (cache GitHub) et recolle la ligne. Si tu vois `aucun ecran trouve`, renomme le modele du PC en **pc garage** ou une piece en **EcranPC**, puis recolle la ligne.
5. **Publie** le jeu : Fichier > Publier sur Roblox.
6. **Quitte et rejoins le jeu** pour etre sur un nouveau serveur (un ancien serveur garde l'ancien script).
7. Choisis la team **GA | Garagiste**, approche-toi du PC, **clique l'ecran** ou appuie sur **E**, puis connecte-toi. La fenetre doit montrer **v5** en bas, puis l'accueil comme le site apres connexion.
8. Si le statut dit HTTP desactive : Accueil > Parametres du jeu > Securite > **Autoriser les requetes HTTP**, puis republie.

## Si ca ne s'ouvre toujours pas, envoie une capture de :
- la **Sortie de Studio juste apres Play** (on doit y lire `[PC Gaby] v5 serveur pret` et `[PC Gaby] v5 pret, ecran trouve: ...`, ou l'erreur precise en rouge), ou
- l'**Explorateur** ouvert sur **ServerScriptService** et **StarterPlayer > StarterPlayerScripts** (on doit y voir PcGabyServeur et PcGabyClient).
