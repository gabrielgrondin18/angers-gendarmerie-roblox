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
local VERSION = "v2 connexion seule"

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
		return "[" .. VERSION .. "] Site injoignable : HTTP desactive ou Apps Script injoignable."
	end
	local bas = string.lower(html)
	if bas:find("gaby auto service", 1, true) then
		return "[" .. VERSION .. "] Apps Script a repondu : GABY AUTO SERVICE - Connexion. Formulaire utilisable ci-dessus."
	end
	return "[" .. VERSION .. "] Apps Script a repondu, mais l'affichage a change. Le formulaire ci-dessus reste utilisable."
end

-- Envoie une action utilisable vers Apps Script (connexion seule, v2).
-- Il faut le doPost decrit dans pc-gaby-instructions.md, cote Apps Script,
-- sinon ton site renvoie sa page HTML et on l'explique au joueur.
local function envoyer(joueur, donnees)
  if not HttpService.HttpEnabled then
    return "[" .. VERSION .. "] HTTP desactive dans le jeu : Parametres du jeu > Securite > Autoriser les requetes HTTP, puis republie."
  end
  donnees.joueurRoblox = joueur.Name
  donnees.team = joueur.Team and joueur.Team.Name or ""
  local corps = HttpService:JSONEncode(donnees)
  local okReq, reponse = pcall(function()
    return HttpService:RequestAsync({Url = URL_APPS_SCRIPT, Method = "POST", Headers = {["Content-Type"] = "application/json"}, Body = corps})
  end)
  if not okReq then
    if tostring(reponse):lower():find("not enabled", 1, true) then
      return "[" .. VERSION .. "] HTTP desactive dans le jeu : Parametres du jeu > Securite > Autoriser les requetes HTTP, puis republie."
    end
    return "[" .. VERSION .. "] Apps Script injoignable (requete refusee avant reponse). Verifie les requetes HTTP du jeu."
  end
  -- Google repond souvent par une redirection 302 vers script.googleusercontent.com :
  -- on la suit nous-memes en GET. Le code d'acces reste dans le corps du POST, jamais dans une URL ni un log.
  local suivi = 0
  while reponse and (reponse.StatusCode == 301 or reponse.StatusCode == 302 or reponse.StatusCode == 303 or reponse.StatusCode == 307 or reponse.StatusCode == 308) and suivi < 3 do
    local lieu = reponse.Headers and (reponse.Headers.Location or reponse.Headers.location)
    if not lieu then break end
    suivi = suivi + 1
    local ok2, rep2 = pcall(function() return HttpService:RequestAsync({Url = lieu, Method = "GET"}) end)
    if not ok2 then return "[" .. VERSION .. "] Apps Script injoignable apres la redirection Google." end
    reponse = rep2
  end
  if not reponse or not reponse.Body or reponse.Body == "" then
    return "[" .. VERSION .. "] Reponse vide d'Apps Script (HTTP " .. tostring(reponse and reponse.StatusCode) .. ")."
  end
  local okJson, decode = pcall(function() return HttpService:JSONDecode(reponse.Body) end)
  if not okJson or type(decode) ~= "table" then
    return "[" .. VERSION .. "] Apps Script a repondu (HTTP " .. tostring(reponse.StatusCode) .. ") mais pas en JSON : doPost absent ou deploiement pas a jour cote Apps Script."
  end
  print("[PC Gaby] " .. VERSION .. " : reponse Apps Script recue (HTTP " .. tostring(reponse.StatusCode) .. ").")
  return "[" .. VERSION .. "] " .. tostring(decode.message or (decode.ok and "Connexion reussie." or "Refuse par Apps Script."))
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
	
	end
	return "Action inconnue."
end

print("[PC Gaby] Serveur " .. VERSION .. " pret, reserve a la team GA | Garagiste.")
