--[[
  PC GABY AUTO SERVICE - CLIENT (LocalScript)
  Reserve a la team : GA | Garagiste
  ============================================================
  STUDIO : StarterPlayer > StarterPlayerScripts > + > LocalScript,
  colle tout ce fichier dedans. Mets aussi pc-gaby-serveur.lua dans
  ServerScriptService (Script normal). Renomme l'ecran du PC : EcranPC
  (ecran / screen / pc / ordinateur dans le nom marche aussi).
  Accueil > Parametres du jeu > Securite > autorise les requetes HTTP.
  Il faut une Team nommee exactement : GA | Garagiste

  IMPORTANT : Roblox ne sait PAS afficher une page web / HTML dans le jeu
  (pas de navigateur, pas d'iframe). Cette fenetre RECREE donc l'affichage
  de ton site Apps Script "GABY AUTO SERVICE / Connexion" en GUI Roblox,
  et le serveur lit ton site Apps Script via HttpService.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local joueur = Players.LocalPlayer
local TEAM_AUTORISEE = "GA | Garagiste"
local VERSION = "v5 clic+E, ecran pc garage"
local DISTANCE_MAX = 24
local pont = ReplicatedStorage:WaitForChild("PontGabyAutoService", 30)

local function dansLaTeam()
	local n = tostring(joueur.Team and joueur.Team.Name or ""):lower():gsub("%s*|%s*", "|"):gsub("^%s+", ""):gsub("%s+$", ""):gsub("%s+", " "); return joueur.Team ~= nil and n == "ga|garagiste"
end
local function creer(classe, parent, proprietes)
	local o = Instance.new(classe)
	for k, v in pairs(proprietes or {}) do o[k] = v end
	o.Parent = parent
	return o
end

local gui = creer("ScreenGui", joueur:WaitForChild("PlayerGui"), {
	Name = "PcGabyAutoService", ResetOnSpawn = false, DisplayOrder = 10,
})
-- Message de refus pour les joueurs hors team
local refus = creer("TextLabel", gui, {
	Name = "Refus", Visible = false, AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(460, 110),
	BackgroundColor3 = Color3.fromRGB(35, 35, 40), TextColor3 = Color3.new(1, 1, 1),
	Font = Enum.Font.GothamBold, TextSize = 19, TextWrapped = true,
	Text = "Acces refuse : ce PC est reserve a la team GA | Garagiste.",
})
creer("UICorner", refus, { CornerRadius = UDim.new(0, 14) })

local fond = creer("Frame", gui, {
	Name = "Fenetre", Visible = false, AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(520, 520),
	BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
})
creer("UICorner", fond, { CornerRadius = UDim.new(0, 16) })
local function texte(parent, txt, pos, taille, couleur, gras)
	return creer("TextLabel", parent, {
		Text = txt, Position = pos, Size = taille, BackgroundTransparency = 1,
		TextColor3 = couleur or Color3.fromRGB(20, 20, 20),
		Font = gras and Enum.Font.GothamBold or Enum.Font.Gotham,
		TextSize = 18, TextWrapped = true,
	})
end
texte(fond, "GABY AUTO SERVICE", UDim2.fromOffset(20, 24), UDim2.fromOffset(480, 40), Color3.fromRGB(200, 30, 40), true).TextSize = 30
texte(fond, "Connexion - GA | Garagiste", UDim2.fromOffset(20, 72), UDim2.fromOffset(480, 32), nil, true).TextSize = 22
texte(fond, VERSION, UDim2.fromOffset(20, 488), UDim2.fromOffset(480, 22), Color3.fromRGB(150, 160, 175)).TextSize = 13
local fermer = creer("TextButton", fond, {
	Text = "X", Position = UDim2.fromOffset(468, 10), Size = UDim2.fromOffset(42, 42),
	BackgroundColor3 = Color3.fromRGB(230, 230, 230), Font = Enum.Font.GothamBold, TextSize = 20,
})
creer("UICorner", fermer, { CornerRadius = UDim.new(0, 10) })
local function champ(y, etiquette, exemple)
	texte(fond, etiquette, UDim2.fromOffset(30, y), UDim2.fromOffset(460, 24), nil, true).TextXAlignment = Enum.TextXAlignment.Left
	local boite = creer("TextBox", fond, {
		Text = "", PlaceholderText = exemple, ClearTextOnFocus = false,
		Position = UDim2.fromOffset(30, y + 28), Size = UDim2.fromOffset(460, 46),
		BackgroundColor3 = Color3.new(1, 1, 1), Font = Enum.Font.Gotham, TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	creer("UICorner", boite, { CornerRadius = UDim.new(0, 8) })
	creer("UIStroke", boite, { Color = Color3.fromRGB(190, 190, 190), Thickness = 1 })
	return boite
end
local champEmploye = champ(130, "Employe", "Nom employe")
local champCode = champ(235, "Code d'acces", "Code d'acces")
local vraiCode, masquage = "", false -- Roblox n'a pas de champ mot de passe : masque en points
champCode:GetPropertyChangedSignal("Text"):Connect(function()
	if masquage then return end
	local affiche = champCode.Text
	if #affiche > #vraiCode then vraiCode ..= affiche:sub(#vraiCode + 1) else vraiCode = vraiCode:sub(1, #affiche) end
	masquage = true; champCode.Text = string.rep("*", #vraiCode); masquage = false
end)
local bouton = creer("TextButton", fond, {
	Text = "SE CONNECTER", Position = UDim2.fromOffset(160, 350), Size = UDim2.fromOffset(200, 50),
	BackgroundColor3 = Color3.fromRGB(0, 110, 255), TextColor3 = Color3.new(1, 1, 1),
	Font = Enum.Font.GothamBold, TextSize = 18,
})
creer("UICorner", bouton, { CornerRadius = UDim.new(0, 10) })
local statut = texte(fond, "", UDim2.fromOffset(25, 420), UDim2.fromOffset(470, 80), Color3.fromRGB(80, 80, 80))
statut.TextSize = 15

local function ouvrir()
	if not dansLaTeam() then
		fond.Visible = false; refus.Visible = true
		task.delay(3, function() refus.Visible = false end)
		return
	end
	refus.Visible = false; fond.Visible = true
	statut.Text = "Lecture de ton site Apps Script..."
	if not pont then statut.Text = "Serveur introuvable : mets pc-gaby-serveur.lua dans ServerScriptService." return end
	task.spawn(function()
		local ok, reponse = pcall(function() return pont:InvokeServer("lireSite") end)
		statut.Text = (ok and tostring(reponse)) or "Le serveur n'a pas repondu. Active les requetes HTTP dans les parametres du jeu."
	end)
end
-- Si le joueur quitte la team pendant que la fenetre est ouverte, on la ferme.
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
bouton.MouseButton1Click:Connect(function()
	if not dansLaTeam() then ouvrir() return end
	if champEmploye.Text == "" or vraiCode == "" then statut.Text = "Ecris le nom de l'employe et le code d'acces." return end
	if not pont then statut.Text = "Serveur introuvable (voir pc-gaby-serveur.lua)." return end
	statut.Text = "Envoi a Apps Script..."
	local code = vraiCode; vraiCode = ""; masquage = true; champCode.Text = ""; masquage = false
	task.spawn(function()
		local ok, reponse = pcall(function() return pont:InvokeServer("connexion", champEmploye.Text, code) end)
		if ok and type(reponse) == "table" then statut.Text = tostring(reponse.message or "") if reponse.ok and reponse.session then afficherAccueil(reponse) end elseif ok then statut.Text = tostring(reponse) else statut.Text = "Envoi impossible : le serveur n'a pas repondu." end
	end)
end)

local function estEcran(piece)
	local n = string.lower(piece.Name)
	local a = piece; while a and a ~= Workspace do local m = string.lower(a.Name); if m == "pc" or m:sub(1, 3) == "pc " or m:sub(1, 3) == "pc-" or m:sub(1, 3) == "pc_" or m:find("ecran", 1, true) or m:find("screen", 1, true) or m:find("ordinateur", 1, true) or m:find("gaby auto", 1, true) then return true end; a = a.Parent end; return false
end
UserInputService.InputBegan:Connect(function(entree, dejaTraite)
	if dejaTraite or fond.Visible then return end
	if entree.UserInputType ~= Enum.UserInputType.MouseButton1
		and entree.UserInputType ~= Enum.UserInputType.Touch then return end
	local camera, perso = Workspace.CurrentCamera, joueur.Character
	local racine = perso and perso:FindFirstChild("HumanoidRootPart")
	if not camera or not racine then return end
	local rayon = camera:ScreenPointToRay(entree.Position.X, entree.Position.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { perso }
	local touche = Workspace:Raycast(rayon.Origin, rayon.Direction * 100, params)
	if touche and estEcran(touche.Instance)
		and (touche.Position - racine.Position).Magnitude <= DISTANCE_MAX then
		ouvrir()
	end
end)
local guiMessage = creer("ScreenGui", joueur:WaitForChild("PlayerGui"), {Name = "PcGabyMessageGui", ResetOnSpawn = false, DisplayOrder = 20}); local etiquetteMessage = creer("TextLabel", guiMessage, {Text = "", Visible = false, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 70), Size = UDim2.fromOffset(520, 44), BackgroundColor3 = Color3.fromRGB(30, 30, 36), TextColor3 = Color3.fromRGB(255, 255, 255), Font = Enum.Font.GothamBold, TextSize = 16, TextWrapped = true}); creer("UICorner", etiquetteMessage, {CornerRadius = UDim.new(0, 10)}); local function montrerMessage(texte) etiquetteMessage.Text = texte; etiquetteMessage.Visible = true; task.delay(4, function() if etiquetteMessage.Text == texte then etiquetteMessage.Visible = false end end) end; local demandeEvent = nil; task.spawn(function() local ouvrirEvent = ReplicatedStorage:WaitForChild("PcGabyOuvrir", 15); demandeEvent = ReplicatedStorage:WaitForChild("PcGabyDemandeOuverture", 15); if ouvrirEvent then ouvrirEvent.OnClientEvent:Connect(function(quoi, team) if quoi == "ouvrir" then ouvrir() elseif quoi == "refus" then montrerMessage("PC Gaby reserve a la team GA | Garagiste (ta team : " .. tostring(team or "aucune") .. ")"); ouvrir() elseif quoi == "loin" then montrerMessage("Approche-toi du PC Gaby, puis clique ou appuie sur E.") end end); print("[PC Gaby] v5 client pret, ouverture serveur branchee (clic ou E)") else warn("[PC Gaby] v5 client : PcGabyOuvrir introuvable, le serveur v5 tourne-t-il ? Le clic local reste actif.") end end); UserInputService.InputBegan:Connect(function(entree, dejaTraite) if dejaTraite or fond.Visible or entree.KeyCode ~= Enum.KeyCode.E then return end; local perso = joueur.Character; local racine = perso and perso:FindFirstChild("HumanoidRootPart"); if not racine then return end; for _, d in ipairs(Workspace:GetDescendants()) do if d:IsA("BasePart") and estEcran(d) and (d.Position - racine.Position).Magnitude <= 16 then if demandeEvent then demandeEvent:FireServer() else ouvrir() end; return end end end); print("[PC Gaby] v5 client pret, reserve a la team GA | Garagiste : clique sur l'ecran du pc garage ou appuie sur E pres du PC.")
