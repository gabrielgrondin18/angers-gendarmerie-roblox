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
 local function W(nom,sx,sy,sz,x,y,z,couleur,ry,rz) local p=Instance.new('WedgePart') p.Name=nom p.Size=Vector3.new(sx,sy,sz) p.CFrame=CFrame.new(x+OX,y+OY,z+OZ)*CFrame.Angles(0,math.rad(ry or 0),math.rad(rz or 0)) p.Color=couleur p.Material=Enum.Material.Slate p.Anchored=true p.Parent=M return p end local function Cyl(nom,len,diam,x,y,z,couleur,rz) local p=Instance.new('Part') p.Name=nom p.Shape=Enum.PartType.Cylinder p.Size=Vector3.new(len,diam,diam) p.CFrame=CFrame.new(x+OX,y+OY,z+OZ)*CFrame.Angles(0,0,math.rad(rz or 90)) p.Color=couleur p.Material=Enum.Material.Metal p.Anchored=true p.Parent=M return p end  P('Soubassement',61,1.6,1.4,0,0.8,17.2,GRIS,Enum.Material.Concrete) P('Corniche',62,0.8,2,0,12.1,17.3,BLANC,Enum.Material.Concrete) P('CornicheBasse',61,0.5,1.5,0,3.2,17.2,BLEU2) for _,x in ipairs({-29,-17,-6,6,17,29}) do P('Pilastre',1.4,12,0.7,x,6,17.6,Color3.fromRGB(225,230,240),Enum.Material.Concrete) P('Chapiteau',2,0.7,0.9,x,11.4,17.6,BLEU) end  for _,x in ipairs({-22,-12,12,22}) do P('EncadrementHaut',7,0.5,0.5,x,9.2,17.7,BLANC) P('AppuiFenetre',7,0.4,0.9,x,4.8,17.8,BLANC,Enum.Material.Concrete) P('VoletG',1.6,4.4,0.25,x-3.9,7,17.6,BLEU) P('VoletD',1.6,4.4,0.25,x+3.9,7,17.6,BLEU) P('CroisillonV',0.25,4,0.2,x,7,17.65,BLANC,nil,false) P('CroisillonH',6,0.25,0.2,x,7,17.65,BLANC,nil,false) end  W('ToitPenteAvant',64,6,20,0,15.5,8,Color3.fromRGB(70,45,40),0,0) W('ToitPenteArriere',64,6,20,0,15.5,-8,Color3.fromRGB(70,45,40),180,0) for i=-6,6 do P('TuileLigne',0.35,0.25,19,i*5,15.7,8.2,Color3.fromRGB(95,60,50),Enum.Material.Slate,false) end Cyl('Faitage',64,0.8,0,18.6,0,Color3.fromRGB(50,35,30),0) Cyl('GouttiereAvant',62,0.55,0,12.3,18.2,GRIS,0) Cyl('GouttiereArriere',62,0.55,0,12.3,-18.2,GRIS,0) for _,x in ipairs({-30,30}) do Cyl('DescenteEau',12,0.4,x,6,18.2,GRIS,90) end P('Cheminee',3,5,3,-18,17,-6,Color3.fromRGB(160,90,70),Enum.Material.Brick) P('ChemineeChapeau',3.8,0.6,3.8,-18,19.8,-6,GRIS,Enum.Material.Concrete)  local marq=P('Marquise',16,0.5,7,0,8.2,20.5,BLEU,Enum.Material.Metal,false) marq.CFrame=CFrame.new(OX,8.2+OY,20.5+OZ)*CFrame.Angles(math.rad(12),0,0) for _,x in ipairs({-7,7}) do Cyl('PoteauMarquise',8,0.45,x,4,23.5,GRIS,90) end for i=0,2 do P('Marche',14-i*2,0.45,1.6,0,0.25+i*0.0,20.5-i*1.2,GRIS,Enum.Material.Concrete) end W('RampeAcces',4,1.2,7,10,0.6,21,GRIS,0,0) local neon=P('EnseigneLumineuse',30,0.5,0.4,0,12.05,17.9,Color3.fromRGB(120,200,255),Enum.Material.Neon,false)  P('SolAccueil',58,0.25,9,0,0.45,12.5,Color3.fromRGB(190,200,220),nil,false) P('SolBureaux',28,0.25,24,-16,0.45,-4,Color3.fromRGB(170,140,105),Enum.Material.WoodPlanks,false) P('SolCellules',15,0.25,24,22,0.45,-4,Color3.fromRGB(100,105,115),Enum.Material.Concrete,false) for x=-28,28,4 do P('PlintheFacade',3.8,0.7,0.25,x,0.75,16.3,BLEU,nil,false) P('DallePlafond',3.8,0.2,3.8,x,11.7,10,BLANC,nil,false) end for x=-24,24,8 do for z=-12,12,8 do P('NeonPlafond',4,0.18,1.2,x,11.5,z,BLANC,Enum.Material.Neon,false) end end  for _,pos in ipairs({{-27,-15},{-4,-15},{-27,0},{-4,0}}) do P('Armoire',5,8,1.6,pos[1],4,pos[2],GRIS,Enum.Material.Metal) for i=0,3 do P('DossierCouleur',0.7,2,0.4,pos[1]-1.5+i,6.5,pos[2]+1,BLEU2,nil,false) end end for _,pos in ipairs({{-23,-11},{-8,-11},{-23,5},{-8,5}}) do P('Clavier',2.6,0.18,1,pos[1],2.55,pos[2]+0.6,NOIR,nil,false) P('Telephone',1,0.35,1.4,pos[1]+2,2.6,pos[2],NOIR,nil,false) P('Tasse',0.5,0.6,0.5,pos[1]-2,2.75,pos[2]+0.5,Color3.fromRGB(200,40,40),nil,false) end for _,x in ipairs({-26,-6,10}) do local af=P('Affiche',5,6,0.25,x,6.5,16.3,BLANC,nil,false) texte(af,x<0 and 'SECURITE' or 'ANGER RP',BLEU2) end for _,pos in ipairs({{-28,14},{28,14},{-28,-15},{12,14}}) do P('PotInterieur',1.6,1.4,1.6,pos[1],0.9,pos[2],Color3.fromRGB(140,80,50)) local a=P('Plante',2.6,2.6,2.6,pos[1],3,pos[2],Color3.fromRGB(45,150,70),Enum.Material.Grass,false) a.Shape=Enum.PartType.Ball end  for c=0,2 do local cz=-12+c*8 P('PorteCelluleCadre',0.35,8.4,6.6,15.2,4.2,cz,NOIR,Enum.Material.Metal) P('SerrureCellule',0.6,1,0.8,14.8,4,cz+2.6,GRIS,Enum.Material.Metal,false) P('WC',1.6,1.6,2,27.5,1,cz-2,BLANC) P('Lavabo',2,0.5,1.6,27.5,2.6,cz+2,BLANC) end  for i=0,4 do P('PorteSectionnelle',22,1.35,0.35,46,1+i*1.45,16.8,Color3.fromRGB(175,185,200),Enum.Material.Metal,false) end for i=0,3 do P('FenetreGarage',3.5,1,0.4,38+i*5.4,6.4,16.9,VERRE,Enum.Material.Glass,false) end P('MarquageGarage',24,0.28,0.5,46,0.5,14,Color3.fromRGB(250,200,40),nil,false) for _,pos in ipairs({{34,20},{58,20},{34,48},{58,48}}) do local cone=P('Cone',1.4,2.2,1.4,pos[1],1.1,pos[2],Color3.fromRGB(240,110,30),nil,false) cone.Shape=Enum.PartType.Cylinder end Cyl('Extincteur',2,0.7,32,1.2,15,Color3.fromRGB(210,30,30),90)  local pan=P('PanneauParking',8,3,0.4,-34,5,50,BLEU) texte(pan,'PARKING',BLEU) P('PoteauPanneau',0.4,5,0.4,-34,2.5,50,GRIS,Enum.Material.Metal) local PIERRE=Color3.fromRGB(205,195,175) local ARDOISE=Color3.fromRGB(55,65,85) local BRIQUE=Color3.fromRGB(165,95,75) for _,x in ipairs({-30,30}) do Cyl('TourAngle',14,7.5,x,7,17,PIERRE,90) local d=P('DomeTour',9,4.5,9,x,15.5,17,ARDOISE,Enum.Material.Slate,false) d.Shape=Enum.PartType.Ball Cyl('FlecheTour',3,0.35,x,19,17,GRIS,90) local b=P('BouleTour',1,1,1,x,20.8,17,BLEU2,nil,false) b.Shape=Enum.PartType.Ball end for _,x in ipairs({-21,21}) do P('AvantCorps',15,13,3.5,x,6.5,18.2,Color3.fromRGB(232,225,210),Enum.Material.Brick) W('ToitAvantCorps',16,3,5,x,14,18.2,ARDOISE,0,0) P('BandePierre',15.4,0.7,3.9,x,10.5,18.2,PIERRE,Enum.Material.Concrete,false) end W('Fronton',22,4,4,0,14.5,18,PIERRE,0,0) local med=P('Medaillon',3,3,0.5,0,13.8,20.2,BLEU2,nil,false) med.Shape=Enum.PartType.Cylinder med.CFrame=CFrame.new(OX,13.8+OY,20.2+OZ)*CFrame.Angles(0,math.rad(90),0) W('MansardAvant',66,4,7,0,13.5,15.5,ARDOISE,0,0) W('MansardArriere',66,4,7,0,13.5,-15.5,ARDOISE,180,0) for _,x in ipairs({-24,-12,0,12,24}) do P('Lucarne',4,4,3,x,14.5,14.5,BLANC,Enum.Material.Brick,false) W('ToitLucarne',5,2,4,x,17.5,14.5,ARDOISE,0,0) P('FenetreLucarne',2.6,2.6,0.3,x,14.5,16.1,VERRE,Enum.Material.Glass,false) end for _,x in ipairs({-22,-12,12,22}) do local a=P('ArcheFenetre',6.4,3.2,0.5,x,9.4,20.1,VERRE,Enum.Material.Glass,false) a.Shape=Enum.PartType.Cylinder a.CFrame=CFrame.new(x+OX,9.4+OY,20.1+OZ)*CFrame.Angles(0,math.rad(90),0) P('Linteau',7.4,0.6,0.7,x,11.2,20.1,PIERRE,Enum.Material.Concrete,false) P('Balcon',8,0.45,2.6,x,4.5,20.8,PIERRE,Enum.Material.Concrete,false) for i=-3,3 do Cyl('BarreauBalcon',1.8,0.16,x+i*1.1,5.6,22,NOIR,90) end Cyl('MainCouranteBalcon',8,0.22,x,6.6,22,NOIR,0) end for i=0,7 do P('EscalierExt',5,0.5,1.6,-36,0.4+i*0.55,20-i*1.5,PIERRE,Enum.Material.Concrete) end local r=P('RampeEscalier',0.35,0.35,13,-38.4,3.2,14.8,NOIR,Enum.Material.Metal,false) r.CFrame=CFrame.new(-38.4+OX,3.2+OY,14.8+OZ)*CFrame.Angles(math.rad(-22),0,0) local cl=P('CloisonDecalee',14,9,0.6,-8,4.5,6,Color3.fromRGB(220,228,240),nil,false) cl.CFrame=CFrame.new(-8+OX,4.5+OY,6+OZ)*CFrame.Angles(0,math.rad(18),0) local cl2=P('CloisonDecalee2',12,9,0.6,10,4.5,-2,Color3.fromRGB(220,228,240),nil,false) cl2.CFrame=CFrame.new(10+OX,4.5+OY,-2+OZ)*CFrame.Angles(0,math.rad(-15),0) for i=0,9 do P('EscalierInt',4,0.45,1.5,26,0.5+i*0.6,12-i*1.4,Color3.fromRGB(160,120,80),Enum.Material.Wood) end for _,pos in ipairs({{-18,12},{18,12},{0,-8}}) do Cyl('TableRonde',0.4,4.5,pos[1],2.4,pos[2],Color3.fromRGB(170,130,90),90) Cyl('PiedTableRonde',2.2,0.5,pos[1],1.1,pos[2],GRIS,90) for i=0,3 do local ang=i*math.pi/2 local ch=P('ChaiseRonde',1.7,1.7,1.7,pos[1]+math.cos(ang)*3.4,1,pos[2]+math.sin(ang)*3.4,BLEU,nil,false) ch.Shape=Enum.PartType.Ball end end for i=-2,2 do local seg=P('ComptoirCourbe',4.2,2.6,1.2,i*4,1.3,13.5-math.abs(i)*0.7,BLEU2,Enum.Material.Wood) seg.CFrame=CFrame.new(i*4+OX,1.3+OY,13.5-math.abs(i)*0.7+OZ)*CFrame.Angles(0,math.rad(i*14),0) end for y=2,11,3 do P('BandePierreFacade',61,0.45,0.5,0,y,17.75,PIERRE,Enum.Material.Concrete,false) end P('Cheminee2',3,6,3,18,17.5,-6,BRIQUE,Enum.Material.Brick) P('Cheminee2Chapeau',3.8,0.6,3.8,18,20.8,-6,GRIS,Enum.Material.Concrete) M.PrimaryPart=M:FindFirstChild('Dalle')
print('✅ GENDARMERIE CREEE ! Modele Gendarmerie_Angers dans Workspace, devant le spawn a X=' .. OX .. ' Z=' .. OZ .. ' - deplace-le si besoin puis enregistre.')
