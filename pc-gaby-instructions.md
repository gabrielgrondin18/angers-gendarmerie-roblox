# PC Gaby Auto Service - CORRECTION : l'ecran ne marchait pas, voici la version simple

## Pourquoi ca ne marchait pas
L'ancienne version exigeait une piece nommee exactement `EcranPC` et un clic vise au rayon camera. Ton PC est un modele en plusieurs morceaux (ecran Windows), assis devant, donc le clic ne trouvait rien et la fenetre ne s'ouvrait pas. Ce n'est pas ta team : sur ta capture, tu es bien en **GA | Garagiste**.

## La correction (une seule ligne)
La nouvelle version trouve l'ecran du PC **toute seule** (nom contenant ecran, screen, monitor, ordinateur, windows, pc..., piece avec SurfaceGui, ou toutes les pieces d'un modele PC), pose un vrai **clic** dessus + la **touche E** en secours, cree la fenetre utilisable, et reste reservee a la team **GA | Garagiste** (controle aussi cote serveur, hors team = "Acces refuse"). Aucun nom a renommer, aucun script a placer a la main : l'installateur remplace l'ancienne version, cree la team si elle manque et tente d'activer les requetes HTTP.

### Fais exactement ca dans Roblox Studio
1. Ouvre ton jeu dans **Roblox Studio** (pas en jeu, dans Studio).
2. Affiche la barre de commande : onglet **Affichage > Barre de commande** (View > Command Bar).
3. Colle cette **une seule ligne** dedans et appuie sur **Entree** :

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/gabrielgrondin18/angers-gendarmerie-roblox/main/pc-gaby-install.lua"))()
```

4. Regarde la **Sortie** (Affichage > Sortie) : tu dois lire `[PC Gaby] INSTALLE ! Pieces de PC trouvees : ...` avec un nombre plus grand que 0. Si c'est 0, renomme le modele de ton PC en `PC` et recolle la meme ligne.
5. **Publie** le jeu : Fichier > Publier sur Roblox.
6. Joue, mets-toi en team **GA | Garagiste**, va pres du PC : **clique l'ecran** OU appuie sur **E** quand "Ouvrir Gaby Auto Service" s'affiche. La fenetre GABY AUTO SERVICE s'ouvre.
7. Si la fenetre dit que le site ne repond pas : Accueil > Parametres du jeu > Securite > active **Autoriser les requetes HTTP**, publie encore.

## Ce que la fenetre sait faire (utilisable)
- Elle lit ton site Apps Script (lien /exec, verifie : GABY AUTO SERVICE, Connexion, Employe + Code d'acces) et confirme ce qu'il affiche. Roblox ne peut pas afficher la page web telle quelle (pas de navigateur dans le jeu), donc l'ecran est recree en GUI Roblox.
- Formulaire Employe + Code d'acces (masque en etoiles) + **SE CONNECTER**, envoye a Apps Script.
- Champ Demande + **ENVOYER LA DEMANDE**, envoye a Apps Script.

## Pour que les envois arrivent vraiment dans Apps Script
Ajoute ce `doPost` dans ton projet Apps Script (Code.gs), branche ta vraie verification a la place de `verifierEmploye`, puis Deployer > Gerer les deploiements > nouvelle version (meme lien /exec) :

```javascript
function doPost(e) {
  var d = JSON.parse(e.postData.contents);
  function repondre(ok, message) {
    return ContentService.createTextOutput(JSON.stringify({ok: ok, message: message}))
      .setMimeType(ContentService.MimeType.JSON);
  }
  if (d.team !== 'GA | Garagiste') return repondre(false, 'Reserve a la team GA | Garagiste.');
  if (d.action === 'demande') {
    var feuille = SpreadsheetApp.getActiveSpreadsheet().getSheetByName('Demandes Roblox')
      || SpreadsheetApp.getActiveSpreadsheet().insertSheet('Demandes Roblox');
    feuille.appendRow([new Date(), d.joueurRoblox, d.texte]);
    return repondre(true, 'Demande envoyee a Gaby Auto Service !');
  }
  if (d.action === 'connexion') {
    var ok = verifierEmploye(d.employe, d.code); // <-- ta verification a brancher
    return repondre(ok, ok ? ('Bienvenue ' + d.employe + ' !') : 'Employe ou code incorrect.');
  }
  return repondre(false, 'Action inconnue.');
}
```

Sans ce `doPost`, la fenetre s'ouvre et lit ton site, mais les envois affichent un message expliquant ce qui manque. Ne teste pas avec un vrai code d'acces tant qu'il n'est pas en place.

## Si ca ne s'ouvre toujours pas, dis-moi
1. Le message exact dans la Sortie apres la ligne (surtout "Pieces de PC trouvees : ?").
2. Si tu vois "Ouvrir Gaby Auto Service" avec la touche E pres du PC.
3. Le nom de ton modele PC dans l'Explorateur (Workspace > ...).
Avec ca, je corrige au lieu de deviner.
