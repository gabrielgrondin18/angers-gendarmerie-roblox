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
local DISTANCE_MAX = 18
local pont = ReplicatedStorage:WaitForChild("PontGabyAutoService", 30)

local function dansLaTeam()
	return joueur.Team ~= nil and joueur.Team.Name == TEAM_AUTORISEE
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
	Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(520, 560),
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
local statut = texte(fond, "", UDim2.fromOffset(25, 420), UDim2.fromOffset(470, 120), Color3.fromRGB(80, 80, 80))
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
bouton.MouseButton1Click:Connect(function()
	if not dansLaTeam() then ouvrir() return end
	if champEmploye.Text == "" or vraiCode == "" then statut.Text = "Ecris le nom de l'employe et le code d'acces." return end
	if not pont then statut.Text = "Serveur introuvable (voir pc-gaby-serveur.lua)." return end
	statut.Text = "Envoi a Apps Script..."
	local code = vraiCode; vraiCode = ""; masquage = true; champCode.Text = ""; masquage = false
	task.spawn(function()
		local ok, reponse = pcall(function() return pont:InvokeServer("connexion", champEmploye.Text, code) end)
		statut.Text = (ok and tostring(reponse)) or "Envoi impossible : verifie les requetes HTTP du jeu."
	end)
end)

local function estEcran(piece)
	local n = string.lower(piece.Name)
	return n:find("ecran", 1, true) or n:find("screen", 1, true) or n == "pc" or n:find("ordinateur", 1, true)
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
print("[PC Gaby] Pret, reserve a la team GA | Garagiste : clique sur EcranPC.")
-- UTILISABLE : en plus de la connexion, la team peut envoyer une demande
-- (texte libre) qui part vers Apps Script via le serveur. Hors team : refuse.
fond.Size = UDim2.fromOffset(520, 720)
statut.Position = UDim2.fromOffset(25, 615)
statut.Size = UDim2.fromOffset(470, 95)
local champDemande = champ(425, "Demande a envoyer a Apps Script", "Ecris ta demande (ex : un client attend, une piece a commander...)")
local boutonEnvoyer = creer("TextButton", fond, {
	Text = "ENVOYER LA DEMANDE", Position = UDim2.fromOffset(140, 540), Size = UDim2.fromOffset(240, 50),
	BackgroundColor3 = Color3.fromRGB(200, 30, 40), TextColor3 = Color3.new(1, 1, 1),
	Font = Enum.Font.GothamBold, TextSize = 17,
})
creer("UICorner", boutonEnvoyer, { CornerRadius = UDim.new(0, 10) })
boutonEnvoyer.MouseButton1Click:Connect(function()
	if not dansLaTeam() then ouvrir() return end
	if champDemande.Text == "" then statut.Text = "Ecris ta demande avant de l'envoyer." return end
	if not pont then statut.Text = "Serveur introuvable (voir pc-gaby-serveur.lua)." return end
	statut.Text = "Envoi de la demande a Apps Script..."
	local texteDemande = champDemande.Text
	task.spawn(function()
		local ok, reponse = pcall(function() return pont:InvokeServer("demande", texteDemande) end)
		statut.Text = (ok and tostring(reponse)) or "Envoi impossible : verifie les requetes HTTP du jeu."
		if ok then champDemande.Text = "" end
	end)
end)
