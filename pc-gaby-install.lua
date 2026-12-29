--[[
PC GABY AUTO SERVICE - INSTALLATEUR v5 (clic ou touche E)
==========================================================
Tu colles UNE ligne dans la barre de commande de Studio, HORS Play
(arrete d'abord la partie avec le bouton Stop), puis tu publies.
Cette v5 telecharge pc-gaby-serveur.lua et pc-gaby-client.lua v5
depuis le depot GitHub : une seule version, plus de copies differentes
entre l'installateur et les fichiers separes (cause du clic mort en v4 :
le client autonome ne reconnaissait que les pieces nommees ecran/screen/pc,
donc rien sur un modele "pc garage" aux pieces nommees Part, et le serveur
autonome n'avait ni ClickDetector ni touche E).
Reserve a la team GA | Garagiste, controle cote serveur. Aucun code
employe n'est lu ni affiche par cet installateur.
]]
local RunService = game:GetService("RunService")
if RunService:IsRunning() then
	warn("[PC Gaby] INSTALLATION REFUSEE : une partie (Play) est en cours. Clique sur Stop, puis recolle la ligne. Rien n'a ete installe.")
	return
end
local HttpService = game:GetService("HttpService")
local BASE = "https://raw.githubusercontent.com/gabrielgrondin18/angers-gendarmerie-roblox/main/"
local function telecharger(nom)
	local ok, source = pcall(function()
		return HttpService:GetAsync(BASE .. nom .. "?v5=" .. tostring(os.time()))
	end)
	if not ok or type(source) ~= "string" or not source:find("v5", 1, true) or not source:find("PcGabyOuvrir", 1, true) then
		warn("[PC Gaby] INSTALLATION REFUSEE : " .. nom .. " v5 introuvable sur GitHub (cache ou HTTP coupe). Attends une minute, verifie que les requetes HTTP sont activees, puis recolle la ligne. Rien n'a ete modifie.")
		return nil
	end
	return source
end
local sourceServeur = telecharger("pc-gaby-serveur.lua")
if not sourceServeur then return end
local sourceClient = telecharger("pc-gaby-client.lua")
if not sourceClient then return end
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local function estAncienGaby(objet)
	if objet.Name:find("PcGaby", 1, true) or objet.Name:find("GabyAuto", 1, true) then return true end
	if objet:IsA("LuaSourceContainer") then
		local ok, source = pcall(function() return objet.Source end)
		if ok and type(source) == "string" and (source:find("GABY AUTO SERVICE", 1, true) or source:find("PcGaby", 1, true) or source:find("PontGaby", 1, true)) then return true end
	end
	return false
end
local supprimes = 0
for _, zone in ipairs({ServerScriptService, StarterPlayer, ReplicatedStorage}) do
	for _, objet in ipairs(zone:GetDescendants()) do
		if objet.Parent and estAncienGaby(objet) then objet:Destroy(); supprimes += 1 end
	end
end
for _, objet in ipairs(Workspace:GetDescendants()) do
	if objet.Parent and (objet.Name == "PcGabyClic" or objet.Name == "PcGabyPrompt") then objet:Destroy() end
end
local serveur = Instance.new("Script")
serveur.Name = "PcGabyServeur"
serveur.Source = sourceServeur
serveur.Parent = ServerScriptService
local scriptsJoueur = StarterPlayer:WaitForChild("StarterPlayerScripts")
local client = Instance.new("LocalScript")
client.Name = "PcGabyClient"
client.Source = sourceClient
client.Parent = scriptsJoueur
local function nomPc(n)
	n = tostring(n or ""):lower()
	return n == "pc" or n:sub(1, 3) == "pc " or n:sub(1, 3) == "pc-" or n:sub(1, 3) == "pc_"
		or n:find("ecran", 1, true) ~= nil or n:find("screen", 1, true) ~= nil
		or n:find("ordinateur", 1, true) ~= nil or n:find("gaby auto", 1, true) ~= nil
end
local trouvees, exemple = 0, nil
for _, objet in ipairs(Workspace:GetDescendants()) do
	if objet:IsA("BasePart") then
		local a = objet
		while a and a ~= Workspace do
			if nomPc(a.Name) then trouvees += 1; exemple = exemple or objet:GetFullName(); break end
			a = a.Parent
		end
	end
end
print("[PC Gaby] INSTALLE v5 : serveur dans ServerScriptService, client dans StarterPlayerScripts (" .. supprimes .. " ancien(s) script(s) supprime(s)).")
if trouvees > 0 then
	print("[PC Gaby] v5 ecran trouve : " .. tostring(exemple) .. " (" .. trouvees .. " piece(s) cliquable(s), clic ou touche E).")
else
	warn("[PC Gaby] v5 installe, mais aucun ecran trouve : renomme le modele du PC en 'pc garage' ou une piece en 'EcranPC', puis recolle la ligne.")
end
print("[PC Gaby] Maintenant : publie le jeu, quitte et rejoins (nouveau serveur), team GA | Garagiste, clique l'ecran ou appuie sur E pres du PC.")
