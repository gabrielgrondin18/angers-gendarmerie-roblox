--[[ PC Angers : ecran cliquable + fenetre DANS le jeu (GUI Roblox)
  IMPORTANT, en toute honnete : Roblox ne peut PAS afficher une page web
  Apps Script dans le jeu (ex : la page de connexion Gaby Auto Service).
  Il n'y a pas de navigateur integre, et les liens externes sont bloques
  dans une experience. Cliquer l'ecran ne peut donc pas ouvrir ton lien
  Apps Script comme une page web, et on ne peut pas se connecter a
  l'application web depuis Roblox.
  L'alternative qui marche, et que ce script installe :
    1. Le joueur clique l'ecran du PC (ClickDetector + touche E / ProximityPrompt).
    2. Une fenetre GUI Roblox s'ouvre DANS le jeu, sans quitter la partie.
    3. Le contenu affiche vient de ton Apps Script, lu par le serveur via
       HttpService. Ton Apps Script doit renvoyer du JSON ou du texte pour
       Roblox (voir apps-script-exemple.gs : ajouter ?format=json a doGet),
       pas la page HTML de connexion.
    4. Le formulaire de la fenetre (nom + message) est envoye a ton
       Apps Script en POST JSON (ex : ligne dans un Google Sheet).

  INSTALLATION (Roblox Studio, sur ta map Angers) :
    1. Accueil > Parametres du jeu > Securite > coche
       "Autoriser les requetes HTTP" (Allow HTTP Requests), puis Enregistrer.
       Sans ca, la fenetre s'ouvre mais le contenu Apps Script ne charge pas.
    2. Renomme la partie ecran de ton PC en "Ecran" (ou laisse : le script
       cherche une partie dont le nom contient ecran / screen / monitor).
       Si aucune n'est trouvee, un PC de demonstration est cree pres du spawn.
    3. Colle ton lien Apps Script /exec dans URL_APPS_SCRIPT ci-dessous
       (le depot est public, donc le lien n'y est pas mis d'avance).
       Deploiement Apps Script : Application Web, executer en tant que moi,
       acces : Tout le monde. Voir apps-script-exemple.gs.
    4. Affichage > Barre de commande, puis colle cette seule ligne :
       loadstring(game:HttpGet('https://raw.githubusercontent.com/gabrielgrondin18/angers-gendarmerie-roblox/main/pc-ecran-fenetre.lua'))()
    5. Publie la map. En jeu : approche-toi du PC et clique l'ecran (ou E).
  Relancer l'installation remplace l'ancienne au lieu de la doubler.
]]

local URL_APPS_SCRIPT = "" -- <-- COLLE ICI ton lien Apps Script se terminant par /exec (avec ?format=json si tu utilises l'exemple)
local TITRE_FENETRE = "💻 PC Angers"

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")
local CollectionService = game:GetService("CollectionService")

for _, endroit in ipairs({ReplicatedStorage, ServerScriptService, StarterPlayer:FindFirstChild("StarterPlayerScripts")}) do
	if endroit then
		for _, nom in ipairs({"PCFenetreEvent", "PCFenetreServeur", "PCFenetreClient"}) do
			local ancien = endroit:FindFirstChild(nom)
			if ancien then ancien:Destroy() end
		end
	end
end
for _, partie in ipairs(CollectionService:GetTagged("PCFenetreEcran")) do
	CollectionService:RemoveTag(partie, "PCFenetreEcran")
	for _, nom in ipairs({"PCFenetreClick", "PCFenetrePrompt", "PCFenetreHint"}) do
		local ancien = partie:FindFirstChild(nom)
		if ancien then ancien:Destroy() end
	end
end

local ecrans = {}
for _, objet in ipairs(Workspace:GetDescendants()) do
	if objet:IsA("BasePart") then
		local nom = string.lower(objet.Name)
		if nom == "ecran" or string.find(nom, "ecran") or string.find(nom, "screen") or string.find(nom, "monitor") then
			table.insert(ecrans, objet)
		end
	end
end

if #ecrans == 0 then
	local ancien = Workspace:FindFirstChild("PC_Angers")
	if ancien then ancien:Destroy() end
	local modele = Instance.new("Model")
	modele.Name = "PC_Angers"
	local base = Workspace:FindFirstChildOfClass("SpawnLocation")
	local origine = base and (base.Position + Vector3.new(6, 0, 0)) or Vector3.new(0, 3, 0)
	local bureau = Instance.new("Part")
	bureau.Name = "Bureau"
	bureau.Size = Vector3.new(6, 0.4, 3)
	bureau.Position = origine + Vector3.new(0, 2, 0)
	bureau.Anchored = true
	bureau.Color = Color3.fromRGB(90, 70, 50)
	bureau.Parent = modele
	local ecran = Instance.new("Part")
	ecran.Name = "Ecran"
	ecran.Size = Vector3.new(4, 2.6, 0.25)
	ecran.Position = origine + Vector3.new(0, 3.8, -0.6)
	ecran.Anchored = true
	ecran.Color = Color3.fromRGB(20, 30, 50)
	ecran.Material = Enum.Material.SmoothPlastic
	ecran.Parent = modele
	modele.PrimaryPart = ecran
	modele.Parent = Workspace
	table.insert(ecrans, ecran)
	print("[PC Fenetre] Aucun ecran trouve : PC de demonstration cree (Workspace > PC_Angers), deplace-le ou tu veux.")
end

for _, ecran in ipairs(ecrans) do
	CollectionService:AddTag(ecran, "PCFenetreEcran")
	local clic = Instance.new("ClickDetector")
	clic.Name = "PCFenetreClick"
	clic.MaxActivationDistance = 14
	clic.Parent = ecran
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "PCFenetrePrompt"
	prompt.ActionText = "Ouvrir"
	prompt.ObjectText = "PC"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = ecran
	local hint = Instance.new("BillboardGui")
	hint.Name = "PCFenetreHint"
	hint.Size = UDim2.new(0, 220, 0, 40)
	hint.StudsOffset = Vector3.new(0, 2.2, 0)
	hint.AlwaysOnTop = true
	local texte = Instance.new("TextLabel")
	texte.Size = UDim2.new(1, 0, 1, 0)
	texte.BackgroundTransparency = 0.35
	texte.BackgroundColor3 = Color3.fromRGB(15, 25, 45)
	texte.TextColor3 = Color3.fromRGB(255, 255, 255)
	texte.Font = Enum.Font.GothamBold
	texte.TextScaled = true
	texte.Text = "💻 Cliquez sur l'ecran"
	texte.Parent = hint
	hint.Parent = ecran
end

local evenement = Instance.new("RemoteEvent")
evenement.Name = "PCFenetreEvent"
evenement:SetAttribute("UrlAppsScript", URL_APPS_SCRIPT)
evenement:SetAttribute("Titre", TITRE_FENETRE)
evenement.Parent = ReplicatedStorage

local sourceServeur = [[
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local evenement = ReplicatedStorage:WaitForChild("PCFenetreEvent")
local url = evenement:GetAttribute("UrlAppsScript") or ""
local dernierEnvoi = {}

local function sansHtml(texte)
	texte = string.gsub(texte, "<[^>]->", " ")
	texte = string.gsub(texte, "&nbsp;", " ")
	texte = string.gsub(texte, "&amp;", "&")
	texte = string.gsub(texte, "&lt;", "<")
	texte = string.gsub(texte, "&gt;", ">")
	texte = string.gsub(texte, "[ \t]+", " ")
	return string.sub(texte, 1, 4000)
end

local function ouvrir(joueur)
	evenement:FireClient(joueur, "ouvrir")
end

local function brancher(ecran)
	local clic = ecran:FindFirstChild("PCFenetreClick")
	if clic then clic.MouseClick:Connect(ouvrir) end
	local prompt = ecran:FindFirstChild("PCFenetrePrompt")
	if prompt then prompt.Triggered:Connect(ouvrir) end
end
for _, ecran in ipairs(CollectionService:GetTagged("PCFenetreEcran")) do brancher(ecran) end
CollectionService:GetInstanceAddedSignal("PCFenetreEcran"):Connect(brancher)

evenement.OnServerEvent:Connect(function(joueur, action, a, b)
	if action == "charger" then
		if url == "" then
			evenement:FireClient(joueur, "contenu", "PC Angers",
				"Fenetre du PC ouverte dans le jeu.\n\nPour afficher ton contenu Apps Script ici, colle ton lien /exec dans URL_APPS_SCRIPT du script pc-ecran-fenetre.lua, relance l'installation, et active les requetes HTTP dans les parametres du jeu.")
			return
		end
		if string.sub(url, 1, 26) ~= "https://script.google.com/" then
			evenement:FireClient(joueur, "contenu", "Erreur", "Le lien configure n'est pas un lien Apps Script (https://script.google.com/.../exec).")
			return
		end
		local ok, reponse = pcall(function() return HttpService:GetAsync(url) end)
		if not ok then
			evenement:FireClient(joueur, "contenu", "Erreur de chargement",
				"Impossible de lire Apps Script. Verifie : requetes HTTP activees dans Studio (Parametres du jeu > Securite), deploiement Apps Script en Application Web accessible a Tout le monde.\n\n" .. tostring(reponse))
			return
		end
		local okJson, donnees = pcall(function() return HttpService:JSONDecode(reponse) end)
		if okJson and type(donnees) == "table" then
			local texte = donnees.texte or ""
			if type(donnees.lignes) == "table" then texte = table.concat(donnees.lignes, "\n") end
			evenement:FireClient(joueur, "contenu", donnees.titre or "PC Angers", string.sub(tostring(texte), 1, 4000))
		else
			evenement:FireClient(joueur, "contenu", "PC Angers", sansHtml(tostring(reponse)))
		end
	elseif action == "envoyer" then
		local maintenant = os.clock()
		if dernierEnvoi[joueur.UserId] and maintenant - dernierEnvoi[joueur.UserId] < 10 then
			evenement:FireClient(joueur, "statut", "Attends quelques secondes avant de renvoyer.")
			return
		end
		dernierEnvoi[joueur.UserId] = maintenant
		local nom = string.sub(tostring(a or ""), 1, 50)
		local message = string.sub(tostring(b or ""), 1, 500)
		if message == "" then
			evenement:FireClient(joueur, "statut", "Ecris un message avant d'envoyer.")
			return
		end
		if url == "" then
			evenement:FireClient(joueur, "statut", "Formulaire pret, mais aucun lien Apps Script configure (URL_APPS_SCRIPT).")
			return
		end
		local ok, reponse = pcall(function()
			return HttpService:PostAsync(url, HttpService:JSONEncode({
				joueur = joueur.Name, userId = joueur.UserId, nom = nom, message = message,
			}), Enum.HttpContentType.ApplicationJson)
		end)
		if ok then
			evenement:FireClient(joueur, "statut", "✅ Envoye ! Merci.")
		else
			evenement:FireClient(joueur, "statut", "❌ Envoi impossible : verifie les requetes HTTP et le deploiement Apps Script.")
			warn("[PC Fenetre] POST Apps Script :", reponse)
		end
	end
end)
]]

local sourceClient = [[
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local evenement = ReplicatedStorage:WaitForChild("PCFenetreEvent")
local joueur = Players.LocalPlayer
local guiParent = joueur:WaitForChild("PlayerGui")
local ancien = guiParent:FindFirstChild("PCFenetreGui")
if ancien then ancien:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "PCFenetreGui"
gui.ResetOnSpawn = false
gui.Parent = guiParent

local fenetre = Instance.new("Frame")
fenetre.Name = "Fenetre"
fenetre.AnchorPoint = Vector2.new(0.5, 0.5)
fenetre.Position = UDim2.new(0.5, 0, 0.5, 0)
fenetre.Size = UDim2.new(0, 540, 0, 440)
fenetre.BackgroundColor3 = Color3.fromRGB(18, 28, 48)
fenetre.BorderSizePixel = 0
fenetre.Visible = false
fenetre.Parent = gui
local coin = Instance.new("UICorner") coin.CornerRadius = UDim.new(0, 12) coin.Parent = fenetre

local titre = Instance.new("TextLabel")
titre.Size = UDim2.new(1, -50, 0, 44)
titre.Position = UDim2.new(0, 14, 0, 0)
titre.BackgroundTransparency = 1
titre.Font = Enum.Font.GothamBold
titre.TextSize = 20
titre.TextXAlignment = Enum.TextXAlignment.Left
titre.TextColor3 = Color3.fromRGB(255, 255, 255)
titre.Text = evenement:GetAttribute("Titre") or "PC Angers"
titre.Parent = fenetre

local fermer = Instance.new("TextButton")
fermer.Size = UDim2.new(0, 36, 0, 36)
fermer.Position = UDim2.new(1, -44, 0, 4)
fermer.BackgroundColor3 = Color3.fromRGB(190, 45, 45)
fermer.Font = Enum.Font.GothamBold
fermer.TextSize = 18
fermer.TextColor3 = Color3.fromRGB(255, 255, 255)
fermer.Text = "X"
fermer.Parent = fenetre
fermer.MouseButton1Click:Connect(function() fenetre.Visible = false end)

local defilement = Instance.new("ScrollingFrame")
defilement.Position = UDim2.new(0, 14, 0, 52)
defilement.Size = UDim2.new(1, -28, 0, 210)
defilement.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
defilement.BorderSizePixel = 0
defilement.ScrollBarThickness = 6
defilement.CanvasSize = UDim2.new(0, 0, 0, 0)
defilement.AutomaticCanvasSize = Enum.AutomaticSize.Y
defilement.Parent = fenetre

local contenu = Instance.new("TextLabel")
contenu.Size = UDim2.new(1, -16, 0, 0)
contenu.Position = UDim2.new(0, 8, 0, 8)
contenu.AutomaticSize = Enum.AutomaticSize.Y
contenu.BackgroundTransparency = 1
contenu.Font = Enum.Font.Gotham
contenu.TextSize = 16
contenu.TextWrapped = true
contenu.TextXAlignment = Enum.TextXAlignment.Left
contenu.TextYAlignment = Enum.TextYAlignment.Top
contenu.TextColor3 = Color3.fromRGB(25, 35, 55)
contenu.Text = "Chargement..."
contenu.Parent = defilement

local function champ(y, hauteur, invite)
	local boite = Instance.new("TextBox")
	boite.Position = UDim2.new(0, 14, 0, y)
	boite.Size = UDim2.new(1, -28, 0, hauteur)
	boite.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	boite.Font = Enum.Font.Gotham
	boite.TextSize = 16
	boite.TextXAlignment = Enum.TextXAlignment.Left
	boite.PlaceholderText = invite
	boite.Text = ""
	boite.ClearTextOnFocus = false
	boite.Parent = fenetre
	return boite
end
local champNom = champ(272, 34, "Ton nom / pseudo RP")
local champMessage = champ(314, 56, "Ton message...")
champMessage.TextWrapped = true
champMessage.TextYAlignment = Enum.TextYAlignment.Top

local envoyer = Instance.new("TextButton")
envoyer.Position = UDim2.new(0, 14, 0, 378)
envoyer.Size = UDim2.new(0, 160, 0, 40)
envoyer.BackgroundColor3 = Color3.fromRGB(35, 130, 70)
envoyer.Font = Enum.Font.GothamBold
envoyer.TextSize = 17
envoyer.TextColor3 = Color3.fromRGB(255, 255, 255)
envoyer.Text = "Envoyer"
envoyer.Parent = fenetre

local statut = Instance.new("TextLabel")
statut.Position = UDim2.new(0, 186, 0, 378)
statut.Size = UDim2.new(1, -200, 0, 40)
statut.BackgroundTransparency = 1
statut.Font = Enum.Font.Gotham
statut.TextSize = 14
statut.TextWrapped = true
statut.TextXAlignment = Enum.TextXAlignment.Left
statut.TextColor3 = Color3.fromRGB(255, 255, 255)
statut.Text = ""
statut.Parent = fenetre

envoyer.MouseButton1Click:Connect(function()
	statut.Text = "Envoi..."
	evenement:FireServer("envoyer", champNom.Text, champMessage.Text)
end)

evenement.OnClientEvent:Connect(function(action, a, b)
	if action == "ouvrir" then
		fenetre.Visible = true
		contenu.Text = "Chargement du contenu Apps Script..."
		statut.Text = ""
		evenement:FireServer("charger")
	elseif action == "contenu" then
		titre.Text = "💻 " .. tostring(a or "PC Angers")
		contenu.Text = tostring(b or "")
	elseif action == "statut" then
		statut.Text = tostring(a or "")
	end
end)
]]

local serveur = Instance.new("Script")
serveur.Name = "PCFenetreServeur"
serveur.Source = sourceServeur
serveur.Parent = ServerScriptService

local scriptsJoueur = StarterPlayer:FindFirstChild("StarterPlayerScripts")
if not scriptsJoueur then
	scriptsJoueur = Instance.new("StarterPlayerScripts")
	scriptsJoueur.Parent = StarterPlayer
end
local client = Instance.new("LocalScript")
client.Name = "PCFenetreClient"
client.Source = sourceClient
client.Parent = scriptsJoueur

print("[PC Fenetre] Installe sur " .. #ecrans .. " ecran(s). Clique l'ecran du PC (ou touche E) en jeu pour ouvrir la fenetre.")
if URL_APPS_SCRIPT == "" then
	print("[PC Fenetre] Pense a coller ton lien Apps Script /exec dans URL_APPS_SCRIPT, puis relance l'installation.")
end
