-- GENDARMERIE COMPLETE - Map Angers (Roblox Studio)
-- METHODE SIMPLE (1 ligne dans la barre de commande) : voir README.md du depot. Ou colle ce script dans un Script de ServerScriptService, lance Play, copie le modele, arrete, colle dans Workspace.
local WS = game:GetService('Workspace')
local old = WS:FindFirstChild('Gendarmerie_Angers') if old then old:Destroy() end
local spawn = WS:FindFirstChildOfClass('SpawnLocation') or WS:FindFirstChild('SpawnLocation', true) local OX, OY, OZ = 0, 0, 0 if spawn then OX = spawn.Position.X OY = spawn.Position.Y + 1 OZ = spawn.Position.Z + 70 else local cam = WS.CurrentCamera if cam then local f = cam.CFrame.LookVector OX = cam.CFrame.Position.X + f.X * 90 OZ = cam.CFrame.Position.Z + f.Z * 90 end end print('Construction gendarmerie a X=' .. OX .. ' Z=' .. OZ) local M = Instance.new('Model') M.Name = 'Gendarmerie_Angers' M.Parent = WS
local BLEU = Color3.fromRGB(0,45,120) local BLEU2 = Color3.fromRGB(30,90,180)
local BLANC = Color3.fromRGB(240,240,240) local GRIS = Color3.fromRGB(120,125,135)
local NOIR = Color3.fromRGB(25,25,30) local VERRE = Color3.fromRGB(150,210,255)
local function P(nom,sx,sy,sz,x,y,z,couleur,mat,collide)
 local p = Instance.new('Part') p.Name = nom p.Size = Vector3.new(sx,sy,sz) p.Position = Vector3.new(x + OX, y + OY, z + OZ)
 p.Color = couleur p.Material = mat or Enum.Material.SmoothPlastic p.Anchored = true p.CanCollide = collide ~= false
 p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth p.Parent = M return p
end
local function texte(part,txt,fond)
 local g = Instance.new('SurfaceGui') g.Face = Enum.NormalId.Back g.Parent = part
 local t = Instance.new('TextLabel') t.Size = UDim2.fromScale(1,1) t.BackgroundColor3 = fond or BLEU
 t.Text = txt t.TextColor3 = BLANC t.Font = Enum.Font.GothamBold t.TextScaled = true t.Parent = g
end
local function lampe(x,y,z)
 local p = P('Lampe',2,0.3,2,x,y,z,BLANC,Enum.Material.Neon,false)
 local l = Instance.new('PointLight') l.Brightness = 1.2 l.Range = 22 l.Color = Color3.fromRGB(255,240,210) l.Parent = p
end
local function bureau(x,z)
 P('Table',6,0.4,3,x,2.2,z,Color3.fromRGB(150,110,70),Enum.Material.Wood)
 P('Pied',0.4,2,2.6,x-2.6,1,z,GRIS) P('Pied',0.4,2,2.6,x+2.6,1,z,GRIS)
 local e = P('Ecran',2.6,1.6,0.2,x,3.4,z-0.8,NOIR) texte(e,'GENDARMERIE',BLEU2)
 P('Chaise',1.8,0.3,1.8,x,1.4,z+2.4,BLEU) P('Dossier',1.8,2.2,0.3,x,2.6,z+3.2,BLEU) P('ChaisePied',0.4,1.4,0.4,x,0.7,z+2.4,GRIS)
end
P('Dalle',90,1,70,0,-0.5,0,GRIS,Enum.Material.Concrete)
P('Parking',70,0.2,22,0,0.1,42,NOIR,Enum.Material.Asphalt,false)
for i=-3,3 do P('LigneParking',0.4,0.25,18,i*10,0.2,42,BLANC,nil,false) end
P('Trottoir',64,0.4,6,0,0.2,24,Color3.fromRGB(180,180,180),Enum.Material.Concrete,false)
P('SolInterieur',60,0.4,34,0,0.2,0,Color3.fromRGB(210,215,225),Enum.Material.SmoothPlastic,false)
P('MurArriere',60,12,1,0,6,-17,BLANC,Enum.Material.Brick)
P('MurGauche',1,12,34,-30,6,0,BLANC,Enum.Material.Brick)
P('MurDroit',1,12,34,30,6,0,BLANC,Enum.Material.Brick)
P('FacadeG',27,12,1,-16.5,6,17,BLANC,Enum.Material.Brick)
P('FacadeD',27,12,1,16.5,6,17,BLANC,Enum.Material.Brick)
P('FacadeHaut',6,5,1,0,9.5,17,BLANC,Enum.Material.Brick)
for _,x in ipairs({-22,-12,12,22}) do local f=P('Fenetre',6,4,0.4,x,7,17.4,VERRE,Enum.Material.Glass,false) f.Transparency=0.35 end
P('BandeauBleu',60,2.5,1.2,0,10.8,17,BLEU)
local enseigne=P('Enseigne',34,3.4,0.6,0,13.8,17.2,BLEU) texte(enseigne,'GENDARMERIE',BLEU)
local sous=P('SousEnseigne',20,1.6,0.5,0,11.2,17.7,BLEU2) texte(sous,'ANGER RP',BLEU2)
P('Toit',64,1,38,0,12.5,0,BLEU,Enum.Material.Slate)
P('ToitHaut',40,2,20,0,14,-4,Color3.fromRGB(40,50,80),Enum.Material.Slate)
for _,x in ipairs({-1.6,1.6}) do local d=P('PorteEntree',3,7,0.3,x,3.5,17,VERRE,Enum.Material.Glass,false) d.Transparency=0.3 end
P('CloisonAccueil',34,10,0.6,-12,5,8,BLANC) P('CloisonCellules',0.6,10,24,14,5,-4,BLANC)
P('CloisonBureau1',0.6,10,18,-16,5,-7,BLANC) P('CloisonBureau2',28,10,0.6,-16,5,2,BLANC)
P('Comptoir',16,3,2.5,0,1.5,12,BLEU) P('ComptoirDessus',17,0.4,3,0,3.2,12,BLANC)
local acc=P('PanneauAccueil',14,2.4,0.4,0,7.5,8.4,BLEU) texte(acc,'ACCUEIL',BLEU)
for _,x in ipairs({-10,-5,5,10}) do P('ChaiseAttente',2,0.3,2,x,1.4,14.5,BLEU2) P('ChaiseAttentePied',0.4,1.4,0.4,x,0.7,14.5,GRIS) end
bureau(-23,-11) bureau(-8,-11) bureau(-23,5) bureau(-8,5)
local b1=P('PanneauBureaux',16,2.2,0.4,-16,8,2.4,BLEU) texte(b1,'BUREAUX',BLEU)
P('TableReunion',12,0.4,5,6,2.2,-11,Color3.fromRGB(150,110,70),Enum.Material.Wood)
for i=-2,2 do P('ChaiseReunion',1.8,0.3,1.8,6+i*2.6,1.4,-7.5,NOIR) P('ChaiseReunion',1.8,0.3,1.8,6+i*2.6,1.4,-14.5,NOIR) end
local aud=P('PanneauAudition',16,2.2,0.4,6,8,-16.4,BLEU) texte(aud,'AUDITION',BLEU)
for c=0,2 do local cz=-12+c*8
 P('CelluleMur',14,9,0.6,22,4.5,cz-3.7,GRIS,Enum.Material.Concrete)
 P('BancCellule',8,1,2.5,24,0.8,cz,GRIS,Enum.Material.Concrete) P('Matelas',7,0.5,2.2,24,1.5,cz,BLEU2)
 for b=0,6 do P('Barreau',0.25,8,0.25,15.2,4,cz-3+b,NOIR,Enum.Material.Metal) end
 P('BarreHaut',0.3,0.3,6.4,15.2,8,cz,NOIR,Enum.Material.Metal)
 local pc=P('PanneauCellule',6,1.6,0.3,15,9.2,cz,NOIR) pc.CFrame=CFrame.new(15 + OX,9.2 + OY,cz + OZ)*CFrame.Angles(0,math.rad(-90),0) texte(pc,'CELLULE '..(c+1),NOIR)
end
P('GarageSol',26,0.4,30,46,0.2,2,Color3.fromRGB(90,95,105),Enum.Material.Concrete,false)
P('GarageMurDroit',1,10,30,59,5,2,BLANC,Enum.Material.Brick)
P('GarageMurArriere',26,10,1,46,5,-13,BLANC,Enum.Material.Brick)
P('GarageFacadeHaut',26,3,1,46,8.5,17,BLANC,Enum.Material.Brick)
P('GarageToit',28,1,32,46,10.5,2,BLEU,Enum.Material.Slate)
local gar=P('EnseigneGarage',18,2.4,0.5,46,8.5,17.6,BLEU) texte(gar,'GARAGE',BLEU)
for i=0,2 do P('PlaceVehicule',0.4,0.25,20,38+i*8,0.45,4,BLANC,nil,false) end
P('MatDrapeau',0.4,22,0.4,-38,11,26,GRIS,Enum.Material.Metal)
P('DrapeauBleu',2.2,4,0.15,-36.8,19.5,26,BLEU2,Enum.Material.Fabric,false)
P('DrapeauBlanc',2.2,4,0.15,-34.6,19.5,26,BLANC,Enum.Material.Fabric,false)
P('DrapeauRouge',2.2,4,0.15,-32.4,19.5,26,Color3.fromRGB(200,30,45),Enum.Material.Fabric,false)
for x=-40,40,8 do if math.abs(x)>6 then P('Cloture',7.6,2.5,0.3,x,1.6,54,GRIS,Enum.Material.Metal) end end
P('PortailG',6,3,0.3,-3.2,1.8,54,BLEU,Enum.Material.Metal,false)
P('PortailD',6,3,0.3,3.2,1.8,54,BLEU,Enum.Material.Metal,false)
for _,pos in ipairs({{0,11,12},{-16,11,-8},{6,11,-11},{22,11,-8},{22,11,4},{46,9.5,2},{-20,11,12},{20,11,12}}) do lampe(pos[1],pos[2],pos[3]) end
for _,x in ipairs({-30,0,30}) do P('Lampadaire',0.4,10,0.4,x,5,36,NOIR,Enum.Material.Metal) lampe(x,10.2,36) end
for _,x in ipairs({-26,26}) do P('Pot',2.4,1.6,2.4,x,0.8,20,Color3.fromRGB(120,70,40)) local a=P('Arbre',3.4,3.4,3.4,x,3.6,20,Color3.fromRGB(40,140,60),Enum.Material.Grass) a.Shape=Enum.PartType.Ball end
M.PrimaryPart=M:FindFirstChild('Dalle')
print('✅ GENDARMERIE CREEE ! Modele Gendarmerie_Angers dans Workspace, devant le spawn a X=' .. OX .. ' Z=' .. OZ .. ' - deplace-le si besoin puis enregistre.')
