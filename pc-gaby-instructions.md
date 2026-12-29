# PC Gaby Auto Service dans Roblox - c'est bon, voici comment faire

## La verite sur l'affichage
Roblox ne peut PAS afficher une page web / HTML dans le jeu : pas de navigateur, pas d'iframe. Ton site Apps Script (verifie : **GABY AUTO SERVICE**, ecran **Connexion**, Employe + Code d'acces) ne s'affichera donc jamais tel quel dans Roblox.

Ce qui est code ici recree cet ecran en fenetre GUI Roblox **utilisable** (boutons et formulaires), reservee a la team **GA | Garagiste** :
- clic sur l'ecran du PC -> la fenetre s'ouvre (team GA | Garagiste seulement, les autres voient "Acces refuse") ;
- le serveur lit ton site Apps Script (HttpService) et confirme dans la fenetre ce qu'il affiche ;
- formulaire Employe + Code d'acces (code masque en etoiles) + bouton SE CONNECTER, envoye a Apps Script ;
- champ Demande + bouton ENVOYER LA DEMANDE, envoye a Apps Script ;
- le controle de team est refait cote serveur : hors team, rien ne se lit ni ne s'envoie.

Ton lien se termine par `/exec` (le mot "liens" colle apres dans ton message a ete retire).

## Dans Roblox Studio, etape par etape
1. Ouvre ton jeu dans **Roblox Studio**.
2. Verifie qu'il existe une **Team** nommee exactement `GA | Garagiste` (service Teams), et mets les garagistes dedans.
3. Clique sur la piece de l'ecran de ton PC et renomme-la **`EcranPC`** (un nom contenant ecran, screen, pc ou ordinateur marche aussi). Il faut etre a moins de 18 studs pour cliquer.
4. **StarterPlayer > StarterPlayerScripts > + > LocalScript** : colle tout le fichier `pc-gaby-client.lua`.
5. **ServerScriptService > + > Script** : colle tout le fichier `pc-gaby-serveur.lua`.
6. **Accueil > Parametres du jeu > Securite** : active **Autoriser les requetes HTTP** (HttpService). Sans ca, la lecture du site est bloquee.
7. **Publie** le jeu, puis teste : en team GA | Garagiste, clique l'ecran -> la fenetre GABY AUTO SERVICE s'ouvre et dit que ton site repond. Hors team -> "Acces refuse".

## Pour que SE CONNECTER et ENVOYER marchent vraiment cote Apps Script
Aujourd'hui ton site ne connait que sa page de connexion : il ne sait pas recevoir les envois de Roblox. Ajoute ce `doPost` dans ton projet Apps Script (fichier Code.gs), adapte la verification a ta facon de stocker les employes, puis **Deployer > Gerer les deploiements > nouvelle version** (garde le meme lien /exec) :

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
    // A ADAPTER : remplace par ta vraie verification employe + code
    // (celle que ta page Connexion utilise deja), sans jamais renvoyer le code.
    var ok = verifierEmploye(d.employe, d.code); // <-- ta fonction a brancher ici
    return repondre(ok, ok ? ('Bienvenue ' + d.employe + ' !') : 'Employe ou code incorrect.');
  }
  return repondre(false, 'Action inconnue.');
}
```

Sans ce `doPost`, la fenetre s'ouvre et lit ton site, mais les envois affichent un message expliquant qu'il manque cette entree cote Apps Script.

## Prudence
- Ne teste pas avec un vrai code d'acces tant que ton `doPost` n'est pas en place.
- Le lien /exec est public : n'y mets jamais de mot de passe en dur dans le code Roblox.
- Les ecrans apres connexion de ton site ne sont pas recrees : dis ce qu'ils contiennent (boutons, listes...) et on les ajoutera en GUI Roblox, un par un.
