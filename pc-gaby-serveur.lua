--[[
  PC GABY AUTO SERVICE - SERVEUR (Script normal)
  Reserve a la team : GA | Garagiste (controle aussi cote serveur,
  donc un joueur hors team ne peut rien lire ni envoyer, meme en trichant)
  ============================================================
  STUDIO : ServerScriptService > + > Script, colle tout ce fichier.
  Mets aussi pc-gaby-client.lua en LocalScript (StarterPlayerScripts).
  Accueil > Parametres du jeu > Securite > autorise les requetes HTTP
  (HttpService). Sans ca, Roblox bloque la lecture de ton site.

  Ton lien Apps Script se termine par /exec
  (le "liens" colle apres /exec dans ton message a ete retire).
]]

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local URL_APPS_SCRIPT = "https://script.google.com/macros/s/AKfycbzSdUe7KZXECjpf-0UV9wJRDQ53L35wgNT13qpSSIKxX9CILwWpE51q1EE0eZkLQLWqIw/exec"
local TEAM_AUTORISEE = "GA | Garagiste"

local pont = ReplicatedStorage:FindFirstChild("PontGabyAutoService")
if not pont then
	pont = Instance.new("RemoteFunction")
	pont.Name = "PontGabyAutoService"
	pont.Parent = ReplicatedStorage
end

local function dansLaTeam(joueur)
	return joueur.Team ~= nil and joueur.Team.Name == TEAM_AUTORISEE
end

-- Lit ton site et dit ce qu'il affiche (Roblox ne peut pas afficher le HTML,
-- donc on reconnait le titre et l'ecran de connexion dans le contenu lu).
local function lireSite()
	local ok, html = pcall(function() return HttpService:GetAsync(URL_APPS_SCRIPT) end)
	if not ok then
		return "Impossible de lire ton site Apps Script. Verifie : requetes HTTP activees dans les parametres du jeu, et lien /exec toujours publie."
	end
	local bas = string.lower(html)
	if bas:find("gaby auto service", 1, true) then
		return "Ton site repond : GABY AUTO SERVICE - ecran Connexion (Employe + Code d'acces). Utilise le formulaire ci-dessus."
	end
	return "Ton site Apps Script repond, mais l'affichage a change. Le formulaire ci-dessus reste utilisable."
end

-- Envoie une action utilisable vers Apps Script (connexion, demande...).
-- Il faut le doPost decrit dans pc-gaby-instructions.md, cote Apps Script,
-- sinon ton site renvoie sa page HTML et on l'explique au joueur.
local function envoyer(joueur, donnees)
	donnees.joueurRoblox = joueur.Name
	donnees.team = joueur.Team and joueur.Team.Name or ""
	local ok, reponse = pcall(function()
		return HttpService:PostAsync(URL_APPS_SCRIPT, HttpService:JSONEncode(donnees), Enum.HttpContentType.ApplicationJson)
	end)
	if not ok then
		return "Envoi impossible. Verifie les requetes HTTP du jeu et que ton Apps Script est bien publie en /exec."
	end
	local okJson, resultat = pcall(function() return HttpService:JSONDecode(reponse) end)
	if okJson and type(resultat) == "table" then
		return tostring(resultat.message or (resultat.ok and "C'est fait !" or "Apps Script a refuse."))
	end
	return "Ton site a recu la demande mais n'a pas encore l'entree Roblox (doPost). Ajoute le code de pc-gaby-instructions.md dans ton projet Apps Script, puis re-publie-le."
end

pont.OnServerInvoke = function(joueur, action, a, b)
	if not dansLaTeam(joueur) then
		return "Acces refuse : ce PC est reserve a la team GA | Garagiste."
	end
	if action == "lireSite" then
		return lireSite()
	elseif action == "connexion" then
		local employe, code = tostring(a or ""):sub(1, 60), tostring(b or ""):sub(1, 60)
		if employe == "" or code == "" then return "Ecris le nom de l'employe et le code d'acces." end
		return envoyer(joueur, { action = "connexion", employe = employe, code = code })
	elseif action == "demande" then
		local texte = tostring(a or ""):sub(1, 500)
		if texte == "" then return "Ecris ta demande avant de l'envoyer." end
		return envoyer(joueur, { action = "demande", texte = texte })
	end
	return "Action inconnue."
end

print("[PC Gaby] Serveur pret, reserve a la team GA | Garagiste.")
