/**
 * Exemple Apps Script pour le PC Roblox (pc-ecran-fenetre.lua).
 *
 * Roblox ne peut pas afficher ta page web Apps Script (connexion Gaby Auto
 * Service par exemple) dans le jeu : pas de navigateur integre.
 * A la place, Roblox lit des DONNEES via HttpService :
 *   - GET  .../exec?format=json  -> renvoie { titre, texte } en JSON,
 *     affiche dans la fenetre GUI du PC en jeu.
 *   - POST .../exec (JSON)       -> recoit le formulaire de la fenetre
 *     { joueur, userId, nom, message } et l'ajoute dans un Google Sheet.
 *
 * Deux facons de l'utiliser :
 *   A. Nouveau projet Apps Script autonome : colle tout ce fichier,
 *      Deployer > Nouveau deploiement > Application Web,
 *      executer en tant que : Moi, acces : Tout le monde.
 *      Copie l'URL /exec + "?format=json" dans URL_APPS_SCRIPT du script Lua.
 *      Attention : le POST part vers la meme URL, donc sans ?format=json
 *      pour l'envoi le script Lua utilise la meme adresse : garde
 *      ?format=json, doPost l'ignore, ca marche quand meme.
 *   B. Dans ton application existante (Gaby Auto Service) : ajoute la
 *      branche format=json au debut de ton doGet existant :
 *        if (e && e.parameter && e.parameter.format === 'json') {
 *          return reponseJsonRoblox();
 *        }
 *      et ajoute doPostRoblox(e) appele depuis ton doPost si le corps
 *      contient "joueur". Ne mets JAMAIS de mot de passe/code d'acces
 *      dans la reponse JSON : tout joueur peut la lire.
 */

function reponseJsonRoblox() {
  var donnees = {
    titre: 'Gaby Auto Service',
    texte: [
      'Bienvenue au PC Gaby Auto Service !',
      '',
      'Depannage 24/24 et 7j/7.',
      'Laisse ton nom et ton message ci-dessous,',
      'l\'equipe te recontactera en jeu.',
      '',
      '(Texte modifiable dans apps-script-exemple.gs, fonction reponseJsonRoblox)'
    ].join('\n')
  };
  return ContentService
    .createTextOutput(JSON.stringify(donnees))
    .setMimeType(ContentService.MimeType.JSON);
}

function doGet(e) {
  if (e && e.parameter && e.parameter.format === 'json') {
    return reponseJsonRoblox();
  }
  // Sans ?format=json : petite page d'info pour les navigateurs.
  // (Dans ton application existante, garde ici ta page de connexion.)
  return HtmlService.createHtmlOutput(
    '<h1>PC Roblox</h1><p>Ajoute ?format=json a l\'URL pour la reponse lue par Roblox.</p>'
  );
}

function doPost(e) {
  var resultat = { ok: false };
  try {
    var donnees = JSON.parse(e.postData.contents);
    var classeur = SpreadsheetApp.getActiveSpreadsheet();
    if (classeur) {
      var feuille = classeur.getSheetByName('Roblox PC') || classeur.insertSheet('Roblox PC');
      feuille.appendRow([
        new Date(),
        String(donnees.joueur || '').slice(0, 50),
        String(donnees.userId || ''),
        String(donnees.nom || '').slice(0, 50),
        String(donnees.message || '').slice(0, 500)
      ]);
    }
    resultat.ok = true;
  } catch (erreur) {
    resultat.erreur = String(erreur);
  }
  return ContentService
    .createTextOutput(JSON.stringify(resultat))
    .setMimeType(ContentService.MimeType.JSON);
}
