--[[
  PC GABY AUTO SERVICE - INSTALLATEUR AUTOMATIQUE (correction ecran)
  ===================================================================
  POURQUOI L'ECRAN NE MARCHAIT PAS : l'ancienne version exigeait une piece
  nommee EcranPC et un clic vise au rayon. Si ton PC est un modele en
  plusieurs morceaux (ecran Windows), le clic ne trouvait rien.

  VERSION v4 accueil site : tu colles UNE ligne dans la barre de commande de
  Studio (voir pc-gaby-instructions.md). Elle installe tout, toute seule :
  le serveur cherche l'ecran du PC automatiquement (nom contenant ecran,
  screen, monitor, ordinateur, windows, pc..., ou piece avec SurfaceGui,
  ou toutes les pieces d'un modele PC), pose un vrai ClickDetector dessus
  + une touche E (ProximityPrompt) en secours, et cree la fenetre.
  Reserve a la team GA | Garagiste, controle aussi cote serveur.
  Aucun nom de piece a renommer.
]]

local SOURCE_SERVEUR = [==[
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local URL = "https://script.google.com/macros/s/AKfycbzSdUe7KZXECjpf-0UV9wJRDQ53L35wgNT13qpSSIKxX9CILwWpE51q1EE0eZkLQLWqIw/exec"
local TEAM = "GA | Garagiste"
local VERSION = "v4 accueil site"
local function obtenir(classe, nom)
	local o = ReplicatedStorage:FindFirstChild(nom)
	if not o then o = Instance.new(classe); o.Name = nom; o.Parent = ReplicatedStorage end
	return o
end
local ouvrirEvent = obtenir("RemoteEvent", "PcGabyOuvrir")
local pont = obtenir("RemoteFunction", "PontGabyAutoService")
local function dansLaTeam(j) return j.Team ~= nil and j.Team.Name == TEAM end
local function ouvrirOuRefus(joueur)
	ouvrirEvent:FireClient(joueur, dansLaTeam(joueur) and "ouvrir" or "refus")
end
local MOTS = {"ecran","screen","monitor","moniteur","ordinateur","windows","display","computer"}
local function nomPc(nom)
	local n = string.lower(nom)
	for _, m in ipairs(MOTS) do if n:find(m, 1, true) then return true end end
	return n == "pc" or n:find(" pc", 1, true) ~= nil or n:find("pc ", 1, true) ~= nil
		or n:find("_pc", 1, true) ~= nil or n:find("pc_", 1, true) ~= nil or n:find("pc-", 1, true) ~= nil
end
local function estCandidate(piece)
	if nomPc(piece.Name) then return true end
	if piece:FindFirstChildOfClass("SurfaceGui") then return true end
	local a = piece.Parent
	while a and a ~= Workspace do
		if a:IsA("Model") and nomPc(a.Name) then return true end
		a = a.Parent
	end
	return false
end
local deja = {}
local function installerSur(piece, avecToucheE)
	if deja[piece] then return end
	deja[piece] = true
	local clic = piece:FindFirstChild("PcGabyClic") or Instance.new("ClickDetector")
	clic.Name = "PcGabyClic"; clic.MaxActivationDistance = 32; clic.Parent = piece
	clic.MouseClick:Connect(ouvrirOuRefus)
	if avecToucheE and not piece:FindFirstChild("PcGabyToucheE") then
		local touche = Instance.new("ProximityPrompt")
		touche.Name = "PcGabyToucheE"
		touche.ActionText = "Ouvrir Gaby Auto Service"
		touche.ObjectText = "PC - GA | Garagiste"
		touche.KeyboardKeyCode = Enum.KeyCode.E
		touche.HoldDuration = 0; touche.MaxActivationDistance = 14
		touche.RequiresLineOfSight = false; touche.Parent = piece
		touche.Triggered:Connect(ouvrirOuRefus)
	end
end
local function chercherEcrans()
	local candidats = {}
	for _, o in ipairs(Workspace:GetDescendants()) do
		if o:IsA("BasePart") and estCandidate(o) then table.insert(candidats, o) end
	end
	if #candidats == 0 then
		warn("[PC Gaby] Aucun ecran de PC trouve pour l'instant. Je re-chercherai tout seul. Si ton PC a un nom bizarre, renomme son modele en PC.")
		return 0
	end
	local plusGrosse = candidats[1]
	for _, p in ipairs(candidats) do
		if p.Size.X * p.Size.Y * p.Size.Z > plusGrosse.Size.X * plusGrosse.Size.Y * plusGrosse.Size.Z then plusGrosse = p end
	end
	for _, p in ipairs(candidats) do installerSur(p, p == plusGrosse) end
	print("[PC Gaby] Ecran(s) trouve(s) : " .. #candidats .. " piece(s) cliquable(s), touche E sur " .. plusGrosse:GetFullName())
	return #candidats
end
task.spawn(function() while chercherEcrans() == 0 do task.wait(5) end end)
Workspace.DescendantAdded:Connect(function() task.defer(chercherEcrans) end)
local function lireSite()
	local ok, html = pcall(function() return HttpService:GetAsync(URL) end)
	if not ok then return "[" .. VERSION .. "] Site injoignable : HTTP desactive ou Apps Script injoignable." end
	if string.lower(html):find("gaby auto service", 1, true) then
		return "[" .. VERSION .. "] Apps Script a repondu : GABY AUTO SERVICE - Connexion. Formulaire utilisable ci-dessus."
	end
	return "[" .. VERSION .. "] Apps Script a repondu. Le formulaire ci-dessus reste utilisable."
end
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
    return HttpService:RequestAsync({Url = URL, Method = "POST", Headers = {["Content-Type"] = "application/json"}, Body = corps})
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
      return HttpService:RequestAsync({Url = URL .. "?action=resultatRoblox&ticket=" .. ticket, Method = "GET"})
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
	if not dansLaTeam(joueur) then return "Acces refuse : reserve a la team GA | Garagiste." end
	if action == "lireSite" then return lireSite() end
	if action == "connexion" then
		local employe, code = tostring(a or ""):sub(1, 60), tostring(b or ""):sub(1, 60)
		if employe == "" or code == "" then return "Ecris le nom de l'employe et le code d'acces." end
		return envoyer(joueur, {action = "connexion", employe = a, code = b})
 elseif action == "ecran" then
  return envoyer(joueur, {action = a, session = b})
 end
	return "Action inconnue."
end
print("[PC Gaby] Serveur " .. VERSION .. " pret, reserve GA | Garagiste. Clique l'ecran ou touche E pres du PC.")
]==]
local SOURCE_CLIENT = [==[
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local joueur = Players.LocalPlayer
local TEAM = "GA | Garagiste"
local VERSION = "v4 accueil site"
local pont = ReplicatedStorage:WaitForChild("PontGabyAutoService", 30)
local ouvrirEvent = ReplicatedStorage:WaitForChild("PcGabyOuvrir", 30)
local function dansLaTeam() return joueur.Team ~= nil and joueur.Team.Name == TEAM end
local function creer(classe, parent, proprietes)
	local o = Instance.new(classe)
	for k, v in pairs(proprietes or {}) do o[k] = v end
	o.Parent = parent
	return o
end
-- Si une ancienne fenetre (avec le champ demande) traine encore, on l'enleve.
for _, autre in ipairs(joueur:WaitForChild("PlayerGui"):GetChildren()) do
  if autre:IsA("ScreenGui") and autre.Name ~= "PcGabyAutoService" then
    local estAncienne = false
    for _, d in ipairs(autre:GetDescendants()) do
      if (d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox")) and (d.Text:find("Demande a envoyer", 1, true) or d.Text:find("ENVOYER LA DEMANDE", 1, true)) then estAncienne = true end
    end
    if estAncienne then print("[PC Gaby] " .. VERSION .. " : ancienne fenetre enlevee (" .. autre.Name .. ")") autre:Destroy() end
  end
end
local ancien = joueur:WaitForChild("PlayerGui"):FindFirstChild("PcGabyAutoService")
if ancien then ancien:Destroy() end
local gui = creer("ScreenGui", joueur.PlayerGui, {Name = "PcGabyAutoService", ResetOnSpawn = false, DisplayOrder = 10})
local refus = creer("TextLabel", gui, {Name = "Refus", Visible = false, AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(460, 110),
	BackgroundColor3 = Color3.fromRGB(35, 35, 40), TextColor3 = Color3.new(1, 1, 1),
	Font = Enum.Font.GothamBold, TextSize = 19, TextWrapped = true,
	Text = "Acces refuse : ce PC est reserve a la team GA | Garagiste."})
creer("UICorner", refus, {CornerRadius = UDim.new(0, 14)})
local fond = creer("Frame", gui, {Name = "Fenetre", Visible = false, AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(520, 520),
	BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0})
creer("UICorner", fond, {CornerRadius = UDim.new(0, 16)})
local function texte(txt, pos, taille, couleur, gras)
	return creer("TextLabel", fond, {Text = txt, Position = pos, Size = taille, BackgroundTransparency = 1,
		TextColor3 = couleur or Color3.fromRGB(20, 20, 20),
		Font = gras and Enum.Font.GothamBold or Enum.Font.Gotham, TextSize = 18, TextWrapped = true})
end
texte("GABY AUTO SERVICE", UDim2.fromOffset(20, 24), UDim2.fromOffset(480, 40), Color3.fromRGB(200, 30, 40), true).TextSize = 30
texte("Connexion - GA | Garagiste", UDim2.fromOffset(20, 72), UDim2.fromOffset(480, 32), nil, true).TextSize = 22
texte(VERSION, UDim2.fromOffset(20, 488), UDim2.fromOffset(480, 22), Color3.fromRGB(150, 160, 175)).TextSize = 13
local fermer = creer("TextButton", fond, {Text = "X", Position = UDim2.fromOffset(468, 10), Size = UDim2.fromOffset(42, 42),
	BackgroundColor3 = Color3.fromRGB(230, 230, 230), Font = Enum.Font.GothamBold, TextSize = 20})
creer("UICorner", fermer, {CornerRadius = UDim.new(0, 10)})
local function champ(y, etiquette, exemple)
	texte(etiquette, UDim2.fromOffset(30, y), UDim2.fromOffset(460, 24), nil, true).TextXAlignment = Enum.TextXAlignment.Left
	local boite = creer("TextBox", fond, {Text = "", PlaceholderText = exemple, ClearTextOnFocus = false,
		Position = UDim2.fromOffset(30, y + 28), Size = UDim2.fromOffset(460, 46),
		BackgroundColor3 = Color3.new(1, 1, 1), Font = Enum.Font.Gotham, TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Left})
	creer("UICorner", boite, {CornerRadius = UDim.new(0, 8)})
	creer("UIStroke", boite, {Color = Color3.fromRGB(190, 190, 190), Thickness = 1})
	return boite
end
local champEmploye = champ(130, "Employe", "Nom employe")
local champCode = champ(235, "Code d'acces", "Code d'acces")
local vraiCode, masquage = "", false
champCode:GetPropertyChangedSignal("Text"):Connect(function()
	if masquage then return end
	local affiche = champCode.Text
	if #affiche > #vraiCode then vraiCode ..= affiche:sub(#vraiCode + 1) else vraiCode = vraiCode:sub(1, #affiche) end
	masquage = true; champCode.Text = string.rep("*", #vraiCode); masquage = false
end)
local function bouton(txt, y, couleur, largeur)
	local b = creer("TextButton", fond, {Text = txt, Position = UDim2.fromOffset((520 - largeur) / 2, y),
		Size = UDim2.fromOffset(largeur, 50), BackgroundColor3 = couleur, TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.GothamBold, TextSize = 17})
	creer("UICorner", b, {CornerRadius = UDim.new(0, 10)})
	return b
end
local boutonConnexion = bouton("SE CONNECTER", 350, Color3.fromRGB(0, 110, 255), 220)
local statut = texte("", UDim2.fromOffset(25, 420), UDim2.fromOffset(470, 80), Color3.fromRGB(80, 80, 80))
statut.TextSize = 15
local function montrerRefus()
	fond.Visible = false; refus.Visible = true
	task.delay(3, function() refus.Visible = false end)
end
local function ouvrir()
	if not dansLaTeam() then montrerRefus() return end
	refus.Visible = false; fond.Visible = true
	statut.Text = "Lecture de ton site Apps Script..."
	if not pont then statut.Text = "Serveur introuvable : relance la ligne d'installation." return end
	task.spawn(function()
		local ok, r = pcall(function() return pont:InvokeServer("lireSite") end)
		statut.Text = (ok and tostring(r)) or "Le serveur n'a pas repondu. Active les requetes HTTP."
	end)
end
if ouvrirEvent then
	ouvrirEvent.OnClientEvent:Connect(function(quoi)
		if quoi == "ouvrir" then ouvrir() else montrerRefus() end
	end)
end
joueur:GetPropertyChangedSignal("Team"):Connect(function()
	if fond.Visible and not dansLaTeam() then fond.Visible = false end
end)
fermer.MouseButton1Click:Connect(function() fond.Visible = false end)
-- ===== Accueil comme le site (apres connexion reussie) =====
local sessionRoblox = nil
local accueil = creer("Frame", fond, {Name = "Accueil", Position = UDim2.fromOffset(0, 70), Size = UDim2.fromOffset(520, 430), BackgroundColor3 = Color3.fromRGB(245, 246, 248), BorderSizePixel = 0, Visible = false, ZIndex = 5})
local function etiquette(parent, txt, x, y, w, h, taille, gras)
  local l = creer("TextLabel", parent, {Text = txt, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(30, 35, 45), Font = gras and Enum.Font.GothamBold or Enum.Font.Gotham, TextSize = taille, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6})
  return l
end
etiquette(accueil, "Accueil", 20, 2, 300, 30, 22, true)
local infoEmploye = etiquette(accueil, "", 20, 32, 480, 24, 14, false)
local statutAccueil = etiquette(accueil, "", 20, 392, 480, 34, 13, false)
local defile = creer("ScrollingFrame", accueil, {Position = UDim2.fromOffset(20, 248), Size = UDim2.fromOffset(480, 138), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, CanvasSize = UDim2.fromOffset(0, 0), ScrollBarThickness = 6, ZIndex = 6})
creer("UICorner", defile, {CornerRadius = UDim.new(0, 8)})
local texteEcran = etiquette(defile, "", 10, 6, 455, 120, 14, false)
texteEcran.TextYAlignment = Enum.TextYAlignment.Top
local function afficherTexteEcran(txt)
  texteEcran.Text = txt
  local hauteur = math.max(120, texteEcran.TextBounds.Y + 16)
  texteEcran.Size = UDim2.fromOffset(455, hauteur)
  defile.CanvasSize = UDim2.fromOffset(0, hauteur + 12)
  defile.CanvasPosition = Vector2.new(0, 0)
end
local function rendre(valeur, niveau, lignes)
  if #lignes > 220 then return end
  local retrait = string.rep("  ", niveau)
  if type(valeur) == "table" then
    local estListe = #valeur > 0
    if estListe then
      for i, item in ipairs(valeur) do
        if type(item) == "table" then table.insert(lignes, retrait .. "- " .. i .. ".") rendre(item, niveau + 1, lignes)
        else table.insert(lignes, retrait .. "- " .. tostring(item)) end
      end
    else
      local cles = {} for k in pairs(valeur) do table.insert(cles, tostring(k)) end table.sort(cles)
      for _, k in ipairs(cles) do
        local v = valeur[k]
        if type(v) == "table" then table.insert(lignes, retrait .. k .. " :") rendre(v, niveau + 1, lignes)
        else table.insert(lignes, retrait .. k .. " : " .. tostring(v)) end
      end
    end
  else table.insert(lignes, retrait .. tostring(valeur)) end
end
local function afficherEcran(titre, action)
  if not action then
    statutAccueil.Text = titre .. " : ecran en cours de recreation dans Roblox, utilise le site pour cet ecran."
    afficherTexteEcran(titre .. "

Ecran en cours : ce formulaire complet arrive dans une prochaine version. Le reste du menu fonctionne deja.")
    return
  end
  statutAccueil.Text = "Chargement : " .. titre .. "..."
  task.spawn(function()
    local ok, r = pcall(function() return pont:InvokeServer("ecran", action, sessionRoblox) end)
    if not ok or type(r) ~= "table" then statutAccueil.Text = "Le serveur n'a pas repondu." return end
    statutAccueil.Text = tostring(r.message or titre)
    if r.sessionExpiree then accueil.Visible = false sessionRoblox = nil statut.Text = tostring(r.message) return end
    if r.donnees ~= nil then local lignes = {titre, ""} rendre(r.donnees, 0, lignes) afficherTexteEcran(table.concat(lignes, "
"))
    else afficherTexteEcran(titre .. "

" .. tostring(r.message or "")) end
  end)
end
local rubriques = {{"Facturer", nil}, {"Clients", "clients"}, {"Location", "locations"}, {"Achat vehicule", "vehicules"}, {"Fiche client", nil}, {"Archives", "archives"}, {"Nouveau devis", "devis"}, {"Tableau de bord", "dashboard"}, {"Employes", nil}, {"Designations", nil}}
for i, rubrique in ipairs(rubriques) do
  local colonne = (i - 1) % 2 local ligne = math.floor((i - 1) / 2)
  local b = creer("TextButton", accueil, {Text = rubrique[1], Position = UDim2.fromOffset(20 + colonne * 245, 62 + ligne * 37), Size = UDim2.fromOffset(235, 32), BackgroundColor3 = Color3.fromRGB(0, 110, 255), TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 15, ZIndex = 6})
  creer("UICorner", b, {CornerRadius = UDim.new(0, 8)})
  local titre, action = rubrique[1], rubrique[2]
  b.MouseButton1Click:Connect(function() afficherEcran(titre, action) end)
end
local boutonDeco = creer("TextButton", accueil, {Text = "Se deconnecter", Position = UDim2.fromOffset(350, 4), Size = UDim2.fromOffset(150, 30), BackgroundColor3 = Color3.fromRGB(200, 40, 40), TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 14, ZIndex = 6})
creer("UICorner", boutonDeco, {CornerRadius = UDim.new(0, 8)})
boutonDeco.MouseButton1Click:Connect(function()
  local s = sessionRoblox sessionRoblox = nil accueil.Visible = false
  statut.Text = "Deconnecte. A bientot !"
  if s and pont then task.spawn(function() pcall(function() return pont:InvokeServer("ecran", "deconnexion", s) end) end) end
end)
local function afficherAccueil(r)
  sessionRoblox = r.session
  infoEmploye.Text = tostring(r.nom or "") .. (r.poste and r.poste ~= "" and (" - " .. tostring(r.poste)) or "") .. (r.role and r.role ~= "" and (" (" .. tostring(r.role) .. ")") or "")
  accueil.Visible = true
  statutAccueil.Text = tostring(r.message or "Bienvenue !")
  afficherTexteEcran("Bienvenue sur Gaby Auto Service.

Choisis une rubrique ci-dessus, comme sur le site : Facturer, Clients, Location, Achat vehicule, Fiche client, Archives, Nouveau devis, Tableau de bord, Employes, Designations.")
end
boutonConnexion.MouseButton1Click:Connect(function()
	if not dansLaTeam() then montrerRefus() return end
	if champEmploye.Text == "" or vraiCode == "" then statut.Text = "Ecris le nom de l'employe et le code d'acces." return end
	if not pont then statut.Text = "Serveur introuvable : relance la ligne d'installation." return end
	statut.Text = "Envoi a Apps Script..."
	local code = vraiCode; vraiCode = ""; masquage = true; champCode.Text = ""; masquage = false
	task.spawn(function()
		local ok, r = pcall(function() return pont:InvokeServer("connexion", champEmploye.Text, code) end)
		if ok and type(r) == "table" then statut.Text = tostring(r.message or "") if r.ok and r.session then afficherAccueil(r) end elseif ok then statut.Text = tostring(r) else statut.Text = "Envoi impossible : le serveur n'a pas repondu." end
	end)
end)
print("[PC Gaby] Fenetre prete. Clique l'ecran du PC ou touche E pres du PC (team GA | Garagiste).")
]==]

-- ===== Installation automatique (barre de commande Studio) =====
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Teams = game:GetService("Teams")
-- Nettoyage renforce : pas seulement PcGabyServeur/PcGabyClient, mais aussi les
-- anciens scripts Gaby copies a la main sous d'autres noms (eux recreaient
-- l'ancienne fenetre avec le champ demande). On ne touche qu'aux scripts dont
-- le code contient un marqueur Gaby evident, et on annonce chaque retrait.
local nbEnleves = 0
local function enlever(objet, raison)
  print("[PC Gaby] v4 : enleve " .. objet:GetFullName() .. " (" .. objet.ClassName .. ", " .. raison .. ")")
  objet:Destroy()
  nbEnleves = nbEnleves + 1
end
local MARQUEURS = {"PontGabyAutoService", "PcGabyOuvrir", "PcGabyAutoService", "ENVOYER LA DEMANDE", "Demande a envoyer", "GABY AUTO SERVICE"}
local function estAncienGaby(objet)
  if not objet:IsA("LuaSourceContainer") then return false end
  local okSrc, src = pcall(function() return objet.Source end)
  if not okSrc or type(src) ~= "string" then return false end
  if src:find("INSTALLATEUR AUTOMATIQUE", 1, true) or src:find("SOURCE_SERVEUR", 1, true) then return false end
  for _, m in ipairs(MARQUEURS) do if src:find(m, 1, true) then return true end end
  return false
end
local scriptsJoueur = StarterPlayer:WaitForChild("StarterPlayerScripts")
local aEnlever = {}
for _, zone in ipairs({ServerScriptService, game:GetService("ServerStorage"), game:GetService("StarterGui"), scriptsJoueur}) do
  for _, objet in ipairs(zone:GetDescendants()) do
    if objet.Name == "PcGabyServeur" or objet.Name == "PcGabyClient" then
      table.insert(aEnlever, {objet, "ancienne installation"})
    elseif estAncienGaby(objet) then
      table.insert(aEnlever, {objet, "ancien script Gaby copie a la main"})
    elseif objet:IsA("ScreenGui") and objet.Name == "PcGabyAutoService" then
      table.insert(aEnlever, {objet, "ancienne fenetre"})
    end
  end
end
for _, paire in ipairs(aEnlever) do if paire[1].Parent then enlever(paire[1], paire[2]) end end
for _, nom in ipairs({"PcGabyOuvrir", "PontGabyAutoService"}) do
  local vieux = ReplicatedStorage:FindFirstChild(nom)
  if vieux then enlever(vieux, "ancien pont, recree proprement") end
end
if nbEnleves == 0 then print("[PC Gaby] v4 : aucun ancien script Gaby trouve.") end
local serveur = Instance.new("Script")
serveur.Name = "PcGabyServeur"
serveur.Source = SOURCE_SERVEUR
serveur.Parent = ServerScriptService
local client = Instance.new("LocalScript")
client.Name = "PcGabyClient"
client.Source = SOURCE_CLIENT
client.Parent = scriptsJoueur
if not Teams:FindFirstChild("GA | Garagiste") then
	local team = Instance.new("Team")
	team.Name = "GA | Garagiste"
	team.TeamColor = BrickColor.new("Bright red")
	team.AutoAssignable = false
	team.Parent = Teams
	print("[PC Gaby] Team GA | Garagiste creee : mets les garagistes dedans.")
end
pcall(function() game:GetService("HttpService").HttpEnabled = true end)
-- Diagnostic immediat : combien de pieces de PC trouvees dans la map ?
local mots = {"ecran","screen","monitor","moniteur","ordinateur","windows","display","computer"}
local trouvees = 0
for _, o in ipairs(game:GetService("Workspace"):GetDescendants()) do
	if o:IsA("BasePart") then
		local n = string.lower(o.Name)
		local ok = o:FindFirstChildOfClass("SurfaceGui") ~= nil or n == "pc"
		for _, m in ipairs(mots) do if n:find(m, 1, true) then ok = true end end
		local a = o.Parent
		while a and not ok do
			if a:IsA("Model") then
				local an = string.lower(a.Name)
				if an == "pc" then ok = true end
				for _, m in ipairs(mots) do if an:find(m, 1, true) then ok = true end end
			end
			a = a.Parent
		end
		if ok then trouvees += 1 end
	end
end
print("[PC Gaby] INSTALLE v4 accueil site ! Pieces de PC trouvees : " .. trouvees .. " - anciens scripts/fenetres enleves : " .. nbEnleves .. " (detail ci-dessus). Fenetre 520x520 sans champ demande, mention 'v4 accueil site' en bas.")
print("[PC Gaby] Requetes HTTP du jeu : " .. (game:GetService("HttpService").HttpEnabled and "activees." or "DESACTIVEES : Parametres du jeu > Securite > Autoriser les requetes HTTP, puis republie."}))
print("[PC Gaby] Maintenant : publie le jeu (Fichier > Publier), joue en team GA | Garagiste, clique l'ecran OU touche E pres du PC.")
if trouvees == 0 then
	warn("[PC Gaby] Aucune piece de PC reconnue : renomme le modele de ton PC en PC, puis relance la meme ligne.")
end
