--[[
  PC GABY AUTO SERVICE - SERVEUR v5 (Script normal, clic ou touche E)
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
local VERSION = "v5 clic+E, ecran pc garage"

local pont = ReplicatedStorage:FindFirstChild("PontGabyAutoService")
if not pont then
	pont = Instance.new("RemoteFunction")
	pont.Name = "PontGabyAutoService"
	pont.Parent = ReplicatedStorage
end

local function normaliserTeam(nom)return (tostring(nom or ""):lower():gsub("%s*|%s*", "|"):gsub("^%s+", ""):gsub("%s+$", ""):gsub("%s+", " "))endlocal function dansLaTeam(joueur)
	return joueur.Team ~= nil and normaliserTeam(joueur.Team.Name) == normaliserTeam(TEAM_AUTORISEE)
end

local ouvrirEvent = ReplicatedStorage:FindFirstChild("PcGabyOuvrir") or Instance.new("RemoteEvent"); ouvrirEvent.Name = "PcGabyOuvrir"; ouvrirEvent.Parent = ReplicatedStorage; local demandeEvent = ReplicatedStorage:FindFirstChild("PcGabyDemandeOuverture") or Instance.new("RemoteEvent"); demandeEvent.Name = "PcGabyDemandeOuverture"; demandeEvent.Parent = ReplicatedStorage; local dernierRefus = {}; local function ouvrirOuRefus(joueur) if dansLaTeam(joueur) then ouvrirEvent:FireClient(joueur, "ouvrir") else local t = os.clock(); if not dernierRefus[joueur] or t - dernierRefus[joueur] > 3 then dernierRefus[joueur] = t; print("[PC Gaby] v5 clic refuse, team=" .. tostring(joueur.Team and joueur.Team.Name or "aucune")); ouvrirEvent:FireClient(joueur, "refus", joueur.Team and joueur.Team.Name or "aucune") end end end; local Workspace = game:GetService("Workspace"); local piecesPc = {}; local deja = {}; local dernierCompte = -1; local function nomPc(n) n = tostring(n or ""):lower(); return n == "pc" or n:sub(1, 3) == "pc " or n:sub(1, 3) == "pc-" or n:sub(1, 3) == "pc_" or n:find("ecran", 1, true) ~= nil or n:find("screen", 1, true) ~= nil or n:find("ordinateur", 1, true) ~= nil or n:find("gaby auto", 1, true) ~= nil end; local function estCandidate(piece) local a = piece; while a and a ~= Workspace do if nomPc(a.Name) then return true end; a = a.Parent end; return false end; local function installerSur(piece) piece.CanQuery = true; if deja[piece] and piece:FindFirstChild("PcGabyClic") then return end; deja[piece] = true; local clic = piece:FindFirstChild("PcGabyClic") or Instance.new("ClickDetector"); clic.Name = "PcGabyClic"; clic.MaxActivationDistance = 32; clic.Parent = piece; clic.MouseClick:Connect(ouvrirOuRefus) end; local function chercherEcrans() local trouvees = {}; local cible = nil; local volume = -1; for _, d in ipairs(Workspace:GetDescendants()) do if d:IsA("BasePart") and estCandidate(d) then table.insert(trouvees, d); installerSur(d); if d.Transparency < 1 then local v = d.Size.X * d.Size.Y * d.Size.Z; if v > volume then volume = v; cible = d end end end end; piecesPc = trouvees; for _, d in ipairs(trouvees) do local p = d:FindFirstChild("PcGabyPrompt"); if p and d ~= cible then p:Destroy() end end; if cible and not cible:FindFirstChild("PcGabyPrompt") then local prompt = Instance.new("ProximityPrompt"); prompt.Name = "PcGabyPrompt"; prompt.ActionText = "Ouvrir le PC Gaby"; prompt.ObjectText = "GABY AUTO SERVICE"; prompt.KeyboardKeyCode = Enum.KeyCode.E; prompt.HoldDuration = 0; prompt.MaxActivationDistance = 16; prompt.RequiresLineOfSight = false; prompt.Parent = cible; prompt.Triggered:Connect(ouvrirOuRefus) end; if #trouvees ~= dernierCompte then dernierCompte = #trouvees; if cible then print("[PC Gaby] v5 pret, ecran trouve: " .. cible:GetFullName() .. " (" .. #trouvees .. " pieces cliquables, clic ou E)") else warn("[PC Gaby] v5 : aucun ecran trouve. Renomme le modele du PC en 'pc garage' ou une piece en 'EcranPC'.") end end end; demandeEvent.OnServerEvent:Connect(function(joueur) local perso = joueur.Character; local racine = perso and perso:FindFirstChild("HumanoidRootPart"); local proche = #piecesPc == 0; if racine then for _, piece in ipairs(piecesPc) do if (piece.Position - racine.Position).Magnitude <= 24 then proche = true; break end end end; if proche then ouvrirOuRefus(joueur) else ouvrirEvent:FireClient(joueur, "loin") end end); local replanifie = false; Workspace.DescendantAdded:Connect(function(d) if (d:IsA("BasePart") or d:IsA("Model")) and estCandidate(d) and not replanifie then replanifie = true; task.delay(1, function() replanifie = false; chercherEcrans() end) end end); task.spawn(chercherEcrans); task.delay(5, chercherEcrans); print("[PC Gaby] v5 serveur pret, team exigee: " .. TEAM_AUTORISEE); -- Lit ton site (v5)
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
local function lireJson(reponse)
  if not reponse or not reponse.Body or reponse.Body == "" then return nil end
  local ok, decode = pcall(function() return HttpService:JSONDecode(reponse.Body) end)
  if ok and type(decode) == "table" and decode.message ~= nil then return decode end
  return nil
end
local function suivreRedirection(reponse)
  local suivi = 0
  while reponse and (reponse.StatusCode == 301 or reponse.StatusCode == 302 or reponse.StatusCode == 303) and suivi < 3 do
    local lieu = reponse.Headers and (reponse.Headers.Location or reponse.Headers.location)
    if not lieu then break end
    suivi = suivi + 1
    local ok, rep = pcall(function() return HttpService:RequestAsync({Url = lieu, Method = "GET"}) end)
    if not ok then return reponse end
    reponse = rep
  end
  return reponse
end
local function envoyer(joueur, donnees)
  if not HttpService.HttpEnabled then
    return {ok = false, message = "[" .. VERSION .. "] HTTP desactive dans le jeu : Parametres du jeu > Securite > Autoriser les requetes HTTP, puis republie."}
  end
  donnees.team = joueur.Team and joueur.Team.Name or ""
  donnees.joueurRoblox = joueur.Name
  -- Ticket aleatoire : Apps Script garde le resultat sous ce ticket, car Roblox
  -- ne recupere pas le JSON apres la redirection 302 de Google (405 constate,
  -- alors que doPost s'execute bien). Le code d'acces reste dans le corps du
  -- POST, jamais dans une URL, un message ou un log ; seul le ticket va en GET.
  local ticket = HttpService:GenerateGUID(false)
  donnees.ticket = ticket
  local corps = HttpService:JSONEncode(donnees)
  local okReq, reponse = pcall(function()
    return HttpService:RequestAsync({Url = URL_APPS_SCRIPT, Method = "POST", Headers = {["Content-Type"] = "application/json"}, Body = corps})
  end)
  if not okReq then
    if tostring(reponse):lower():find("not enabled", 1, true) then
      return {ok = false, message = "[" .. VERSION .. "] HTTP desactive dans le jeu : Parametres du jeu > Securite > Autoriser les requetes HTTP, puis republie."}
    end
    return {ok = false, message = "[" .. VERSION .. "] Apps Script injoignable (POST refuse avant reponse). Verifie les requetes HTTP du jeu."}
  end
  local codePost = reponse and reponse.StatusCode or 0
  local decode = lireJson(suivreRedirection(reponse))
  if decode then
    print("[PC Gaby] " .. VERSION .. " : reponse Apps Script recue (POST HTTP " .. tostring(codePost) .. ").")
    decode.message = "[" .. VERSION .. "] " .. tostring(decode.message) return decode
  end
  local codeGet = 0
  for essai = 1, 10 do
    task.wait(0.7)
    local okGet, repGet = pcall(function()
      return HttpService:RequestAsync({Url = URL_APPS_SCRIPT .. "?action=resultatRoblox&ticket=" .. ticket, Method = "GET"})
    end)
    if okGet then
      repGet = suivreRedirection(repGet)
      codeGet = repGet and repGet.StatusCode or 0
      local resultat = lireJson(repGet)
      if resultat and not resultat.enAttente then
        print("[PC Gaby] " .. VERSION .. " : resultat recupere par ticket (POST HTTP " .. tostring(codePost) .. ", GET HTTP " .. tostring(codeGet) .. ").")
        resultat.message = "[" .. VERSION .. "] " .. tostring(resultat.message) return resultat
      end
    end
  end
  return {ok = false, message = "[" .. VERSION .. "] Pas de resultat Apps Script (POST HTTP " .. tostring(codePost) .. ", GET ticket HTTP " .. tostring(codeGet) .. "). Reessaie dans un moment."}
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
	if action == "ecran" then return envoyer(joueur, { action = tostring(a), session = tostring(b) }) end; return "Action inconnue."
end

print("[PC Gaby] Serveur " .. VERSION .. " pret, reserve a la team GA | Garagiste.")
