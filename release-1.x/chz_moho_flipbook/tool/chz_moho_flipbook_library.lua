-- **************************************************
-- AI Flipbook Pose Library  (Moho Tools-panel tool)   v0.4
-- A panel on the canvas showing every pose and riffle that Moho Flipbook has saved
-- in the selected bone layer, each shown with its picture so you can see what it is.
-- v0.4: TRASH. Forgetting moves a pose or riffle to the Trash tab (its actions are renamed
--       "trash pose: NAME" / "trash riffle: NAME", on the bone layer and every layer inside, so
--       Flipbook no longer lists them). In Trash: RESTORE puts them back; DELETE FOREVER and
--       EMPTY TRASH remove the actions for good. Needs Moho's script RenameAction.
-- v0.3: ALL tab (poses and riffles together); X closes the panel to a small tab, click it to open.
-- v0.2: tiles show the same pictures as the Fimeline (read from <file>_chz_flipbook_fagepics.txt, which
--       Flipbook keeps beside the .moho). A pose with no picture yet falls back to a stick
--       figure. Pictures exist once the file is saved and the pose has been a fage.
--       Right-click a tile (or Alt-click, or double-click) for a menu: ADD TO TIMELINE puts the
--       pose on the playhead's frame as a real fage (riffles: as a copy or as a reference),
--       using Moho Flipbook's own routines, so Flipbook must be installed.
--   Click a tile to select it; Ctrl-click adds or removes; Shift-click selects a range.
--   ALL / NONE select every tile on the tab or none.
--   FORGET SELECTED removes the saved poses (or riffles) from the bone layer AND from
--   the layers inside it, the same way Flipbook's own "Forget" does.
--   CLEAN UP removes leftover pose / riffle actions on inner layers whose bone-layer
--   action is gone (left behind when a pose was deleted in Moho's Actions window).
-- Fages already on the timeline are never touched: a fage holds its own keys.
-- Separate from Moho Flipbook: it reads the same actions ("pose: NAME" / "riffle: NAME")
-- and never changes the Flipbook script or its settings.
-- Written by Claude (AI) for Douglas Craven, 2026
-- **************************************************

ScriptName = "CHZ_MohoFlipbookLibrary"
CHZ_MohoFlipbookLibrary = {}
local T = CHZ_MohoFlipbookLibrary

function T:Name()        return "CHZ Flipbook Pose Library" end
function T:Version()     return "0.4" end
function T:UILabel()     return "Flipbook Pose Library (AI): see, select and forget saved poses and riffles" end
function T:Creator()     return "Cheesoid (Doug Craven using Anthropic Claude)" end
function T:Description() return "Shows Moho Flipbook's saved poses and riffles as stick figures; select several and forget them" end
function T:ColorizeIcon() return true end
function T:IsRelevant(moho) return true end

local PFX = { pose = "pose: ", riffle = "riffle: " }
T.tab = "all"
T.closed = false
T.sel = {}           -- [full action name] = true
T.anchor = nil
T.page = 1
T.data = nil         -- result of Scan
T.dataKey = nil
T.scale = 1.5

local function boneLayerOf(moho)
	local l = moho.layer
	if l == nil then return nil end
	local ok, isBone = pcall(function() return l:IsBoneType() end)
	if ok and isBone then return moho:LayerAsBone(l) end
	local c = nil
	pcall(function() c = l:ControllingBoneLayer() end)
	return c
end
function T:IsEnabled(moho) return boneLayerOf(moho) ~= nil end

local function clean(s) s = tostring(s or ""); return (s:gsub("[\r\n]+$", ""):gsub("^%s+", ""):gsub("%s+$", "")) end
local function uuid(l) local u = nil; pcall(function() u = l:UUID() end); return u or tostring(l) end

-- every layer inside the bone layer (any depth), not the bone layer itself
local function innerLayers(moho, bl)
	local out = {}
	local function walk(parent)
		local g = nil
		pcall(function() g = moho:LayerAsGroup(parent) end)
		if g == nil then return end
		for i = 0, g:CountLayers() - 1 do
			local l = g:Layer(i)
			table.insert(out, l)
			local grp = false
			pcall(function() grp = l:IsGroupType() end)
			if grp then walk(l) end
		end
	end
	walk(bl)
	return out
end

local function actionNames(layer)
	local list = {}
	pcall(function()
		for i = 0, layer:CountActions() - 1 do list[#list + 1] = layer:ActionName(i) end
	end)
	return list
end

local TRASH = "trash "
-- kind ("pose"/"riffle"), name, and whether it is in the trash
local function kindOf(full)
	local trashed = false
	if full:sub(1, #TRASH) == TRASH then trashed = true; full = full:sub(#TRASH + 1) end
	for k, p in pairs(PFX) do if full:sub(1, #p) == p then return k, full:sub(#p + 1), trashed end end
	return nil
end
local function canRename(layer)
	local ok, t = pcall(function() return type(layer.RenameAction) end)
	return ok and t == "function"
end
local function hasAction(layer, name)
	for _, n in ipairs(actionNames(layer)) do if n == name then return true end end
	return false
end

-- ---------- stick figure: forward kinematics from the action's keys ----------
local function skipBone(b)
	local n = string.lower(b.name or "")
	if n:find("dial", 1, true) or n:find("target", 1, true) or n:find("root", 1, true) then return true end
	return (b.strength or 1) == 0
end

local function readBones(skel, frame)
	local v = {}
	for i = 0, skel:CountBones() - 1 do
		local b = skel:Bone(i)
		local p = b.fAnimPos:GetValue(frame)
		local name = ""
		pcall(function() name = b:Name() end)
		local st = 1
		pcall(function() st = b.fStrength end)
		v[i] = { x = p.x, y = p.y, ang = b.fAnimAngle:GetValue(frame), scl = b.fAnimScale:GetValue(frame),
			len = b.fLength or 0, par = b.fParent or -1, name = name, strength = st }
	end
	return v
end

local function figure(v, n)
	local W = {}
	local function world(i, depth)
		if W[i] then return W[i] end
		local b = v[i]
		local px, py, pa = 0, 0, 0
		if b.par and b.par >= 0 and v[b.par] and depth < 200 then
			local p = world(b.par, depth + 1)
			px, py, pa = p.x, p.y, p.a
		end
		local c, s = math.cos(pa), math.sin(pa)
		local x, y = px + c * b.x - s * b.y, py + s * b.x + c * b.y
		local a = pa + b.ang
		local L = b.len * (b.scl or 1)
		W[i] = { x = x, y = y, a = a, tx = x + math.cos(a) * L, ty = y + math.sin(a) * L }
		return W[i]
	end
	local segs, all = {}, {}
	for i = 0, n - 1 do
		local w = world(i, 0)
		local s = { w.x, w.y, w.tx, w.ty }
		all[#all + 1] = s
		if not skipBone(v[i]) then segs[#segs + 1] = s end
	end
	if #segs == 0 then segs = all end
	return segs
end

-- read one action's pose (action frame 1) on top of the rest pose
function T:PoseFigure(moho, bl, skel, full, rest)
	local v = {}
	for i, b in pairs(rest) do v[i] = { x = b.x, y = b.y, ang = b.ang, scl = b.scl, len = b.len, par = b.par, name = b.name, strength = b.strength } end
	pcall(function()
		bl:ActivateAction(full)
		for i = 0, skel:CountBones() - 1 do
			local b = skel:Bone(i)
			if b.fAnimPos:CountKeys() > 0 then local p = b.fAnimPos:GetValue(1); v[i].x, v[i].y = p.x, p.y end
			if b.fAnimAngle:CountKeys() > 0 then v[i].ang = b.fAnimAngle:GetValue(1) end
			if b.fAnimScale:CountKeys() > 0 then v[i].scl = b.fAnimScale:GetValue(1) end
		end
	end)
	return figure(v, skel:CountBones()), v
end

-- ---------- Flipbook's fage pictures ----------
-- same file, format and key as Moho Flipbook (read only; this tool never writes it)
local function picPath(moho)
	local path = ""
	pcall(function() path = moho.document:Path() or "" end)
	if path == "" then return nil end
	local base = path:gsub("%.[^%.\\/]*$", "")
	-- Flipbook's own name first; the beta name if Flipbook hasn't renamed it yet
	local new = base .. "_chz_flipbook_fagepics.txt"
	local fh = io.open(new, "r")
	if fh then fh:close(); return new end
	return base .. "_fagepics.txt"
end
local function numbers(s) local t = {}; for w in s:gmatch("%S+") do t[#t + 1] = tonumber(w) end; return t end
local function boxOf(shot)
	local x1, y1, x2, y2 = math.huge, math.huge, -math.huge, -math.huge
	for _, it in ipairs(shot.items) do
		local p = it.pts
		for j = 1, #p - 1, 2 do
			if p[j] < x1 then x1 = p[j] end; if p[j] > x2 then x2 = p[j] end
			if p[j + 1] < y1 then y1 = p[j + 1] end; if p[j + 1] > y2 then y2 = p[j + 1] end
		end
	end
	if x1 == math.huge then return nil end
	return { x1, y1, x2, y2 }
end
local function readPics(path)
	local pics = {}
	if not path then return pics end
	pcall(function()
		local fh = io.open(path, "r")
		if not fh then return end
		local cur, key, current = nil, nil, false
		for line in fh:lines() do
			local tag = line:sub(1, 1)
			if tag == "V" then current = (line:match("^V%s+(%d+)") == "2")
			elseif not current then   -- a file from an older Flipbook build: skip
				key = nil
			elseif tag == "F" then key = line:match("^F%s+(%S+)"); cur = { items = {} }
			elseif cur and tag == "P" then
				local n = numbers(line:sub(2)); local pts = {}
				for j = 5, #n do pts[#pts + 1] = n[j] end
				if #pts >= 6 then cur.items[#cur.items + 1] = { fill = true, r = n[1], g = n[2], b = n[3], a = n[4], pts = pts } end
			elseif cur and tag == "L" then
				local n = numbers(line:sub(2)); local pts = {}
				for j = 7, #n do pts[#pts + 1] = n[j] end
				if #pts >= 4 then cur.items[#cur.items + 1] = { r = n[1], g = n[2], b = n[3], a = n[4], w = n[5], closed = n[6] == 1, pts = pts } end
			elseif cur and tag == "E" then
				cur.box = boxOf(cur)
				if key and cur.box and #cur.items > 0 then pics[key] = cur end
				cur, key = nil, nil
			end
		end
		fh:close()
	end)
	return pics
end
local function hash2(s)
	local h1, h2 = 5381, 0
	for i = 1, #s do
		local c = s:byte(i)
		h1 = (h1 * 33 + c) % 4294967296
		h2 = (c + h2 * 65599) % 4294967296
	end
	return string.format("%08x%08x", math.floor(h1), math.floor(h2))
end
-- the key Flipbook gives a pose: every bone's angle, position and scale
local function sigOf(vals)
	local t = {}
	for i = 0, #vals do
		local b = vals[i]
		if b then t[#t + 1] = string.format("%.4f,%.4f,%.4f,%.4f", b.ang, b.x, b.y, b.scl) end
	end
	return hash2(table.concat(t, ";"))
end

-- ---------- scan the bone layer ----------
function T:Scan(moho)
	local bl = boneLayerOf(moho)
	if bl == nil then self.data = nil; return end
	local skel = bl:Skeleton()
	local d = { pose = {}, riffle = {}, trash = {}, orphans = {}, layer = bl }
	-- which action is active now, to put it back afterwards
	local cur = nil
	pcall(function() cur = bl:CurrentAction() end)
	if cur == "" then cur = nil end
	pcall(function() bl:ActivateAction(nil) end)
	local rest = skel and readBones(skel, 0) or {}
	local have = {}
	for _, full in ipairs(actionNames(bl)) do
		local kind, name, trashed = kindOf(full)
		if kind then
			have[full] = true
			local it = { full = full, name = name, kind = kind, trashed = trashed, uses = 0, segs = {} }
			if skel then it.segs, it.vals = self:PoseFigure(moho, bl, skel, full, rest) end
			table.insert(trashed and d.trash or d[kind], it)
		end
	end
	pcall(function() if cur then bl:ActivateAction(cur) else bl:ActivateAction(nil) end end)
	pcall(function() bl:UpdateCurFrame() end)
	-- how many fages carry each name (Flipbook keeps fage names as timeline markers)
	local count = {}
	local m = nil
	pcall(function() m = moho.document.fTimelineMarkers end)
	if m == nil then pcall(function() m = bl.fTimelineMarkers end) end
	if m then
		pcall(function()
			for k = 0, m:CountKeys() - 1 do
				local s = clean(m:GetValueByID(k))
				if s ~= "" then count[s] = (count[s] or 0) + 1 end
			end
		end)
	end
	-- pictures: first by the pose's own values, then from a fage on the timeline with its name
	local pics = readPics(picPath(moho))
	local frames = {}
	if m then
		pcall(function()
			for k = 0, m:CountKeys() - 1 do
				local s = clean(m:GetValueByID(k))
				if s ~= "" and frames[s] == nil then frames[s] = m:GetKeyWhen(k) end
			end
		end)
	end
	for _, kind in ipairs({ "pose", "riffle", "trash" }) do
		for _, it in ipairs(d[kind]) do
			if it.vals then it.pic = pics[sigOf(it.vals)] end
			if it.pic == nil and it.kind == "pose" and frames[it.name] and skel then
				pcall(function() it.pic = pics[sigOf(readBones(skel, frames[it.name]))] end)
			end
			it.vals = nil
		end
	end
	for _, kind in ipairs({ "pose", "riffle", "trash" }) do
		for _, it in ipairs(d[kind]) do it.uses = count[it.name] or 0 end
		table.sort(d[kind], function(a, b) return a.name:lower() < b.name:lower() end)
	end
	-- leftovers on inner layers
	for _, l in ipairs(innerLayers(moho, bl)) do
		for _, full in ipairs(actionNames(l)) do
			if kindOf(full) and not have[full] then
				local ln = "?"
				pcall(function() ln = l:Name() end)
				table.insert(d.orphans, { layer = l, full = full, layerName = ln })
			end
		end
	end
	self.data = d
	self.dataKey = uuid(bl)
	-- drop selections that no longer exist
	for full in pairs(self.sel) do if not have[full] then self.sel[full] = nil end end
end

-- ---------- adding to the timeline (through Moho Flipbook's own routines) ----------
local function flipbook()
	for _, nm in ipairs({ "CHZ_MohoFlipbook" }) do
		local fb = _G[nm]
		if type(fb) == "table" and type(fb.PlaceSavedPose) == "function" then return fb end
	end
	return nil
end
function T:AddToTimeline(moho, it, asRef)
	local fb = flipbook()
	if fb == nil then
		LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Moho Flipbook isn't installed.", "Adding to the timeline uses Flipbook's own routines.", nil, "OK", nil, nil)
		return
	end
	if moho.frame < 1 then
		LM.GUI.Alert(LM.GUI.ALERT_INFO, "Move the playhead to frame 1 or later first.", "Frame 0 is the rig's rest pose.", nil, "OK", nil, nil)
		return
	end
	local bl = self.data and self.data.layer
	if bl and moho.layer ~= bl then pcall(function() moho:SetSelLayer(bl) end) end
	local f = moho.frame
	local ok, err = pcall(function()
		fb._exCache = nil
		if it.kind == "pose" then fb:PlaceSavedPose(moho, it.name)
		elseif asRef then fb:PasteRiffleRef(moho, it.name)
		else fb:PasteRiffleCopy(moho, it.name) end
	end)
	fb._exCache = nil
	if not ok then
		LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Couldn't add '" .. it.name .. "' to the timeline.", tostring(err), nil, "OK", nil, nil)
		return
	end
	self:Scan(moho)
	self.note = "'" .. it.name:upper() .. "' ADDED AT FRAME " .. string.format("%d", f)
end

-- right mouse button (Moho 14.4+ reports which button); Alt-click and double-click also work
local function isRight(e)
	local b = nil
	pcall(function() b = e.mouseBut end)
	if b == nil then return false end
	for _, c in ipairs({ "MOUSE_RIGHT", "MOUSE_BUTTON_RIGHT", "RIGHT_BUTTON", "MOUSE_RBUTTON" }) do
		local v = nil
		pcall(function() v = LM[c] end)
		if v == nil then pcall(function() v = LM.GUI[c] end) end
		if v == nil then pcall(function() v = MOHO[c] end) end
		if v ~= nil then return b == v end
	end
	return b == 2
end

-- ---------- forgetting ----------
function T:Forget(moho, list)
	local bl = self.data and self.data.layer
	if bl == nil or #list == 0 then return end
	local inner = innerLayers(moho, bl)
	pcall(function() moho.document:PrepUndo(bl) end)
	local done, failed = 0, {}
	for _, it in ipairs(list) do
		for _, l in ipairs(inner) do pcall(function() l:DeleteAction(it.full) end) end
		local ok = pcall(function() bl:DeleteAction(it.full) end)
		if ok then done = done + 1 else table.insert(failed, it.name) end
		self.sel[it.full] = nil
	end
	moho.document:SetDirty()
	pcall(function() moho:UpdateUI() end)
	self:Scan(moho)
	if #failed > 0 then
		LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Couldn't remove: " .. table.concat(failed, ", "),
			"Delete those actions in Moho's Actions window instead.", nil, "OK", nil, nil)
	end
	self.note = string.format("%d DELETED", done)
end

-- rename an action on the bone layer and on every layer inside it that has it
function T:RenameEverywhere(moho, old, new)
	local bl = self.data.layer
	local layers = { bl }
	for _, l in ipairs(innerLayers(moho, bl)) do layers[#layers + 1] = l end
	local ok = true
	for _, l in ipairs(layers) do
		if hasAction(l, old) then
			if not pcall(function() l:RenameAction(old, new) end) then ok = false end
		end
	end
	return ok and hasAction(bl, new)
end
local function freeName(bl, want)
	if not hasAction(bl, want) then return want end
	local n = 2
	while hasAction(bl, want .. " (" .. n .. ")") do n = n + 1 end
	return want .. " (" .. n .. ")"
end

function T:MoveToTrash(moho, list)
	local bl = self.data and self.data.layer
	if bl == nil or #list == 0 then return end
	if not canRename(bl) then
		LM.GUI.Alert(LM.GUI.ALERT_WARNING, "This version of Moho can't rename actions from a script, so the Trash can't be used.",
			"Use Delete forever in the menu instead, or rename the actions in Moho's Actions window.", nil, "OK", nil, nil)
		return
	end
	pcall(function() moho.document:PrepUndo(bl) end)
	local done = 0
	for _, it in ipairs(list) do
		if self:RenameEverywhere(moho, it.full, freeName(bl, TRASH .. it.full)) then done = done + 1 end
		self.sel[it.full] = nil
	end
	moho.document:SetDirty()
	pcall(function() moho:UpdateUI() end)
	self:Scan(moho)
	self.note = done .. " MOVED TO TRASH"
end

function T:Restore(moho, list)
	local bl = self.data and self.data.layer
	if bl == nil or #list == 0 or not canRename(bl) then return end
	pcall(function() moho.document:PrepUndo(bl) end)
	local done, renamed = 0, {}
	for _, it in ipairs(list) do
		local back = PFX[it.kind] .. it.name
		local target = freeName(bl, back)
		if self:RenameEverywhere(moho, it.full, target) then
			done = done + 1
			if target ~= back then renamed[#renamed + 1] = target:sub(#PFX[it.kind] + 1) end
		end
		self.sel[it.full] = nil
	end
	moho.document:SetDirty()
	pcall(function() moho:UpdateUI() end)
	self:Scan(moho)
	self.note = done .. " RESTORED"
	if #renamed > 0 then
		LM.GUI.Alert(LM.GUI.ALERT_INFO, "A pose or riffle with the same name already exists, so these came back under new names:",
			table.concat(renamed, ", "), nil, "OK", nil, nil)
	end
end

function T:AskDeleteForever(moho, list)
	if #list == 0 then return end
	local names = {}
	for i, it in ipairs(list) do if i <= 10 then names[#names + 1] = it.name end end
	if #list > 10 then names[#names + 1] = "... and " .. (#list - 10) .. " more" end
	if LM.GUI.Alert(LM.GUI.ALERT_QUESTION, "Delete " .. #list .. " item(s) forever?",
		table.concat(names, ", ") .. "\n\nTheir actions are removed from the bone layer and every layer inside it. Fages already on the timeline keep their keys.",
		nil, "Delete forever", "Cancel", nil) == 0 then
		self:Forget(moho, list)
	end
end

function T:CleanUp(moho)
	local o = self.data and self.data.orphans or {}
	if #o == 0 then return end
	local lines = {}
	for i, it in ipairs(o) do if i <= 8 then lines[#lines + 1] = it.layerName .. ": " .. it.full end end
	if #o > 8 then lines[#lines + 1] = "... and " .. (#o - 8) .. " more" end
	if LM.GUI.Alert(LM.GUI.ALERT_QUESTION, "Remove " .. #o .. " leftover action(s) from layers inside the bone layer?",
		table.concat(lines, "\n"), nil, "Remove", "Cancel", nil) ~= 0 then return end
	pcall(function() moho.document:PrepUndo(self.data.layer) end)
	for _, it in ipairs(o) do pcall(function() it.layer:DeleteAction(it.full) end) end
	moho.document:SetDirty()
	pcall(function() moho:UpdateUI() end)
	self:Scan(moho)
	self.note = #o .. " LEFTOVER(S) REMOVED"
end

-- ---------- drawing helpers ----------
local function V(x, y) local v = LM.Vector2:new_local(); v:Set(x, y); return v end
local function fillRect(g, x1, y1, x2, y2)
	g:BeginShape()
	g:AddLine(V(x1, y1), V(x2, y1)); g:AddLine(V(x2, y1), V(x2, y2))
	g:AddLine(V(x2, y2), V(x1, y2)); g:AddLine(V(x1, y2), V(x1, y1))
	g:EndShape()
end
local function roundPts(x1, y1, x2, y2, r)
	r = math.max(0, math.min(r, (x2 - x1) / 2, (y2 - y1) / 2))
	local pts = {}
	for _, c in ipairs({ { x2 - r, y1 + r, -90 }, { x2 - r, y2 - r, 0 }, { x1 + r, y2 - r, 90 }, { x1 + r, y1 + r, 180 } }) do
		for s = 0, 6 do local a = math.rad(c[3] + s * 15); pts[#pts + 1] = { c[1] + r * math.cos(a), c[2] + r * math.sin(a) } end
	end
	return pts
end
local function roundRect(g, x1, y1, x2, y2, r)
	local p = roundPts(x1, y1, x2, y2, r)
	for i = 1, #p do local q = p[i % #p + 1]; g:DrawLine(p[i][1], p[i][2], q[1], q[2]) end
end
local function roundFill(g, x1, y1, x2, y2, r)
	local p = roundPts(x1, y1, x2, y2, r)
	g:BeginShape()
	for i = 1, #p do local q = p[i % #p + 1]; g:AddLine(V(p[i][1], p[i][2]), V(q[1], q[2])) end
	g:EndShape()
end

-- stroke font on a 4 x 6 grid (same as Layer Sequencer)
local FONT = {
	A={{0,6,0,1,2,0,4,1,4,6},{0,3,4,3}}, B={{0,6,0,0,3,0,4,1,4,2,3,3,0,3},{3,3,4,4,4,5,3,6,0,6}},
	C={{4,1,3,0,1,0,0,1,0,5,1,6,3,6,4,5}}, D={{0,0,0,6,3,6,4,5,4,1,3,0,0,0}},
	E={{4,0,0,0,0,6,4,6},{0,3,3,3}}, F={{4,0,0,0,0,6},{0,3,3,3}},
	G={{4,1,3,0,1,0,0,1,0,5,1,6,3,6,4,5,4,3,2,3}}, H={{0,0,0,6},{4,0,4,6},{0,3,4,3}},
	I={{1,0,3,0},{2,0,2,6},{1,6,3,6}}, J={{4,0,4,5,3,6,1,6,0,5}}, K={{0,0,0,6},{4,0,0,3,4,6}},
	L={{0,0,0,6,4,6}}, M={{0,6,0,0,2,3,4,0,4,6}}, N={{0,6,0,0,4,6,4,0}},
	O={{1,0,3,0,4,1,4,5,3,6,1,6,0,5,0,1,1,0}}, P={{0,6,0,0,3,0,4,1,4,2,3,3,0,3}},
	Q={{1,0,3,0,4,1,4,5,3,6,1,6,0,5,0,1,1,0},{2,4,4,6}}, R={{0,6,0,0,3,0,4,1,4,2,3,3,0,3},{2,3,4,6}},
	S={{4,1,3,0,1,0,0,1,0,2,1,3,3,3,4,4,4,5,3,6,1,6,0,5}}, T={{0,0,4,0},{2,0,2,6}},
	U={{0,0,0,5,1,6,3,6,4,5,4,0}}, V={{0,0,2,6,4,0}}, W={{0,0,1,6,2,3,3,6,4,0}},
	X={{0,0,4,6},{4,0,0,6}}, Y={{0,0,2,3,4,0},{2,3,2,6}}, Z={{0,0,4,0,0,6,4,6}},
	["0"]={{1,0,3,0,4,1,4,5,3,6,1,6,0,5,0,1,1,0}}, ["1"]={{1,1,2,0,2,6},{1,6,3,6}},
	["2"]={{0,1,1,0,3,0,4,1,4,2,0,6,4,6}}, ["3"]={{0,0,4,0,2,2,3,2,4,3,4,5,3,6,1,6,0,5}},
	["4"]={{3,6,3,0,0,4,4,4}}, ["5"]={{4,0,0,0,0,3,3,3,4,4,4,5,3,6,0,6}},
	["6"]={{3,0,1,0,0,1,0,5,1,6,3,6,4,5,4,4,3,3,0,3}}, ["7"]={{0,0,4,0,1,6}},
	["8"]={{1,0,3,0,4,1,4,2,3,3,1,3,0,2,0,1,1,0},{1,3,0,4,0,5,1,6,3,6,4,5,4,4,3,3}},
	["9"]={{4,3,1,3,0,2,0,1,1,0,3,0,4,1,4,5,3,6,1,6}}, ["-"]={{1,3,3,3}}, ["_"]={{0,6,4,6}},
	["."]={{2,5,2,6}}, ["?"]={{0,1,1,0,3,0,4,1,4,2,2,4,2,5}}, ["!"]={{2,0,2,4},{2,5,2,6}},
	["+"]={{2,1,2,5},{0,3,4,3}}, ["/"]={{4,0,0,6}}, [":"]={{2,1,2,2},{2,4,2,5}}, ["|"]={{2,0,2,6}},
	["("]={{3,0,1,2,1,4,3,6}}, [")"]={{1,0,3,2,3,4,1,6}}, ["'"]={{2,0,2,2}}, ["="]={{0,2,4,2},{0,4,4,4}},
	["<"]={{3,0,0,3,3,6}}, [">"]={{1,0,4,3,1,6}},
}
local function text(g, s, x, y, h)
	s = tostring(s):upper()
	local k = h / 6
	for i = 1, #s do
		local strokes = FONT[s:sub(i, i)]
		if strokes then
			for _, st in ipairs(strokes) do
				for j = 1, #st - 3, 2 do g:DrawLine(x + st[j] * k, y + st[j + 1] * k, x + st[j + 2] * k, y + st[j + 3] * k) end
			end
		end
		x = x + 5.5 * k
	end
	return x
end
local function textWidth(s, h) return #tostring(s) * 5.5 * h / 6 end
local function fit(s, h, w) s = tostring(s):upper(); while #s > 1 and textWidth(s, h) > w do s = s:sub(1, -2) end; return s end
local function inRect(r, x, y) return r and x >= r[1] and x <= r[3] and y >= r[2] and y <= r[4] end

local function scaledGraphics(real, S)
	local p = {}
	local function sv(v) local n = LM.Vector2:new_local(); n:Set(v.x * S, v.y * S); return n end
	function p:DrawLine(a, b, c, d) real:DrawLine(a * S, b * S, c * S, d * S) end
	function p:AddLine(a, b) real:AddLine(sv(a), sv(b)) end
	function p:FillCirclePixelRadius(v, r) real:FillCirclePixelRadius(sv(v), r * S) end
	function p:SetPenWidth(w) real:SetPenWidth(w * S) end
	return setmetatable(p, { __index = function(_, k)
		local f = real[k]
		if type(f) == "function" then return function(_, ...) return f(real, ...) end end
		return f
	end })
end

-- the stick figure inside a box (Moho y is up, the screen's is down)
local function drawFigure(g, segs, bx1, by1, bx2, by2)
	if #segs == 0 then return end
	local x0, x1, y0, y1 = math.huge, -math.huge, math.huge, -math.huge
	for _, s in ipairs(segs) do
		x0 = math.min(x0, s[1], s[3]); x1 = math.max(x1, s[1], s[3])
		y0 = math.min(y0, s[2], s[4]); y1 = math.max(y1, s[2], s[4])
	end
	local w, h = math.max(x1 - x0, 1e-6), math.max(y1 - y0, 1e-6)
	local k = math.min((bx2 - bx1) / w, (by2 - by1) / h)
	local ox = (bx1 + bx2) / 2 - (x0 + x1) / 2 * k
	local oy = (by1 + by2) / 2 + (y0 + y1) / 2 * k
	for _, s in ipairs(segs) do
		g:DrawLine(ox + s[1] * k, oy - s[2] * k, ox + s[3] * k, oy - s[4] * k)
		g:FillCirclePixelRadius(V(ox + s[1] * k, oy - s[2] * k), 1.6)
	end
end

-- Flipbook's picture inside a box: every piece in stacking order
local function drawArt(g, shot, bx1, by1, bx2, by2)
	local b = shot.box
	local w, h = math.max(b[3] - b[1], 1e-6), math.max(b[4] - b[2], 1e-6)
	local sc = math.min((bx2 - bx1) / w, (by2 - by1) / h)
	local ox = (bx1 + bx2) / 2 - (b[1] + b[3]) / 2 * sc
	local oy = (by1 + by2) / 2 + (b[2] + b[4]) / 2 * sc
	for _, it in ipairs(shot.items) do
		local p = it.pts
		local n = #p / 2
		g:SetColor(it.r, it.g, it.b, it.a)
		if it.fill then
			if n >= 3 then
				g:BeginShape()
				for j = 1, n do
					local j2 = j % n + 1
					g:AddLine(V(ox + p[2 * j - 1] * sc, oy - p[2 * j] * sc), V(ox + p[2 * j2 - 1] * sc, oy - p[2 * j2] * sc))
				end
				g:EndShape()
			end
		else
			g:SetPenWidth(math.max(0.7, math.min(2.2, (it.w or 0) * sc)))
			for j = 1, n - 1 do
				g:DrawLine(ox + p[2 * j - 1] * sc, oy - p[2 * j] * sc, ox + p[2 * j + 1] * sc, oy - p[2 * j + 2] * sc)
			end
			if it.closed and n > 2 then g:DrawLine(ox + p[2 * n - 1] * sc, oy - p[2 * n] * sc, ox + p[1] * sc, oy - p[2] * sc) end
		end
	end
end

-- the tiles on the current tab
function T:Items()
	local d = self.data
	if d == nil then return {} end
	if self.tab ~= "all" then return d[self.tab] or {} end
	local all = {}
	for _, it in ipairs(d.pose) do all[#all + 1] = it end
	for _, it in ipairs(d.riffle) do all[#all + 1] = it end
	table.sort(all, function(a, b)
		if a.kind ~= b.kind then return a.kind == "pose" end
		return a.name:lower() < b.name:lower()
	end)
	return all
end

-- ---------- the panel ----------
local COLS, ROWS = 6, 2
function T:DrawMe(moho, view)
	local bl = boneLayerOf(moho)
	if self.data == nil or (bl and self.dataKey ~= uuid(bl)) then pcall(function() self:Scan(moho) end) end
	local g = scaledGraphics(view:Graphics(), self.scale or 1)
	local d = self.data
	local items = self:Items()
	local tw, th, gap = 84, 104, 6
	local x1, y1 = 12, 12
	local w = 16 + COLS * tw + (COLS - 1) * gap
	local hh = 24
	local h = hh + 8 + ROWS * th + (ROWS - 1) * gap + 34
	local per = COLS * ROWS
	local pages = math.max(1, math.ceil(#items / per))
	if self.page > pages then self.page = pages end
	self.hits = { tiles = {} }
	g:Push()
	local m = g:CurrentTransform(); m:Invert(); g:ApplyMatrix(m)
	g:SetSmoothing(true)
	if self.closed then
		local label = "POSE LIBRARY"
		local r = { x1, y1, x1 + textWidth(label, 7) + 30, y1 + 20 }
		g:SetColor(30, 30, 34, 232); roundFill(g, r[1], r[2], r[3], r[4], 5)
		g:SetColor(0, 0, 0, 255); g:SetPenWidth(1); roundRect(g, r[1], r[2], r[3], r[4], 5)
		g:SetColor(255, 255, 255, 255); g:SetPenWidth(1.6); text(g, label, r[1] + 8, r[2] + 7, 7)
		-- an arrow pointing down: click to open
		g:SetColor(220, 220, 225, 255)
		g:BeginShape()
		g:AddLine(V(r[3] - 15, r[2] + 8), V(r[3] - 7, r[2] + 8)); g:AddLine(V(r[3] - 7, r[2] + 8), V(r[3] - 11, r[2] + 13)); g:AddLine(V(r[3] - 11, r[2] + 13), V(r[3] - 15, r[2] + 8))
		g:EndShape()
		self.hits.open = r
		self.panel = r
		g:Pop()
		return
	end
	g:SetColor(30, 30, 34, 232); roundFill(g, x1, y1, x1 + w, y1 + h, 6)
	g:SetColor(0, 0, 0, 255); g:SetPenWidth(1); roundRect(g, x1, y1, x1 + w, y1 + h, 6)
	-- title and tabs
	g:SetColor(255, 255, 255, 255); g:SetPenWidth(2)
	local tx = text(g, "POSE LIBRARY", x1 + 10, y1 + 8, 8) + 16
	for _, tab in ipairs({ { "all", "ALL" }, { "pose", "POSES" }, { "riffle", "RIFFLES" }, { "trash", "TRASH" } }) do
		local n = 0
		if d then n = (tab[1] == "all") and (#d.pose + #d.riffle) or #d[tab[1]] end
		local label = tab[2] .. " " .. n
		local r = { tx, y1 + 4, tx + textWidth(label, 7) + 14, y1 + 20 }
		local on = (self.tab == tab[1])
		if on then g:SetColor(255, 214, 90, 255) else g:SetColor(70, 70, 78, 255) end
		roundFill(g, r[1], r[2], r[3], r[4], 4)
		if on then g:SetColor(25, 25, 30, 255) else g:SetColor(220, 220, 225, 255) end
		g:SetPenWidth(1.5); text(g, label, r[1] + 7, r[2] + 5, 7)
		self.hits["tab_" .. tab[1]] = r
		tx = r[3] + 6
	end
	-- close button (top right)
	do
		local r = { x1 + w - 24, y1 + 4, x1 + w - 6, y1 + 20 }
		g:SetColor(70, 70, 78, 255); roundFill(g, r[1], r[2], r[3], r[4], 4)
		g:SetColor(230, 230, 235, 255); g:SetPenWidth(1.8)
		g:DrawLine(r[1] + 5, r[2] + 4, r[3] - 5, r[4] - 4); g:DrawLine(r[1] + 5, r[4] - 4, r[3] - 5, r[2] + 4)
		self.hits.close = r
	end
	if self.note then
		g:SetColor(150, 230, 150, 255); g:SetPenWidth(1.3)
		local s = fit(self.note, 6.5, x1 + w - 34 - (tx + 10))
		text(g, s, x1 + w - 34 - textWidth(s, 6.5), y1 + 9, 6.5)
	end
	-- tiles
	local top = y1 + hh + 8
	if d == nil then
		g:SetColor(200, 200, 205, 255); g:SetPenWidth(1.3)
		text(g, "SELECT A BONE LAYER (OR A LAYER INSIDE ONE)", x1 + 10, top + 10, 7)
	elseif #items == 0 then
		g:SetColor(200, 200, 205, 255); g:SetPenWidth(1.3)
		local msg = ({ all = "NO SAVED POSES OR RIFFLES IN THIS BONE LAYER", pose = "NO SAVED POSES IN THIS BONE LAYER",
			riffle = "NO SAVED RIFFLES IN THIS BONE LAYER", trash = "THE TRASH IS EMPTY" })[self.tab]
		text(g, msg, x1 + 10, top + 10, 7)
	end
	local first = (self.page - 1) * per + 1
	for n = first, math.min(#items, first + per - 1) do
		local it = items[n]
		local slot = n - first
		local cx = x1 + 8 + (slot % COLS) * (tw + gap)
		local cy = top + math.floor(slot / COLS) * (th + gap)
		local r = { cx, cy, cx + tw, cy + th }
		local selected = self.sel[it.full]
		g:SetColor(52, 52, 60, 255); roundFill(g, r[1], r[2], r[3], r[4], 5)
		local dim = it.trashed
		if it.kind == "riffle" then g:SetColor(190, 120, 235, 255) else g:SetColor(240, 150, 50, 255) end
		fillRect(g, r[1] + 3, r[2] + 1, r[3] - 3, r[2] + 4)
		if it.pic then
			-- a light card behind the picture, like the Fimeline's tiles
			g:SetColor(236, 233, 226, 255); roundFill(g, r[1] + 4, r[2] + 7, r[3] - 4, r[4] - 28, 3)
			pcall(function() drawArt(g, it.pic, r[1] + 7, r[2] + 9, r[3] - 7, r[4] - 30) end)
		else
			g:SetColor(235, 235, 240, 255); g:SetPenWidth(1.6)
			drawFigure(g, it.segs, r[1] + 8, r[2] + 10, r[3] - 8, r[4] - 30)
		end
		if dim then g:SetColor(30, 30, 34, 120); roundFill(g, r[1], r[2] + 5, r[3], r[4] - 28, 4) end
		g:SetColor(245, 245, 245, 255); g:SetPenWidth(1.4)
		local nm = fit(it.name, 6.5, tw - 8)
		text(g, nm, (r[1] + r[3]) / 2 - textWidth(nm, 6.5) / 2, r[4] - 24, 6.5)
		local u = (it.uses == 1) and "1 FAGE" or (it.uses .. " FAGES")
		if it.kind == "riffle" then u = "RIFFLE" end
		if it.trashed then u = (it.kind == "riffle") and "RIFFLE IN TRASH" or "POSE IN TRASH" end
		g:SetColor(it.uses > 0 and 150 or 120, it.uses > 0 and 200 or 120, it.uses > 0 and 255 or 128, 255); g:SetPenWidth(1.1)
		u = fit(u, 5.5, tw - 8)
		text(g, u, (r[1] + r[3]) / 2 - textWidth(u, 5.5) / 2, r[4] - 12, 5.5)
		if selected then
			g:SetColor(80, 200, 255, 255); g:SetPenWidth(2.5); roundRect(g, r[1] - 1, r[2] - 1, r[3] + 1, r[4] + 1, 6)
		else
			g:SetColor(0, 0, 0, 255); g:SetPenWidth(1); roundRect(g, r[1], r[2], r[3], r[4], 5)
		end
		table.insert(self.hits.tiles, { r = r, it = it, idx = n })
	end
	-- footer buttons
	local fy = y1 + h - 26
	local bx = x1 + 8
	local function btn(id, label, live, tone)
		local bw = textWidth(label, 7) + 16
		local r = { bx, fy, bx + bw, fy + 18 }
		local c = tone or { 80, 80, 90 }
		g:SetColor(c[1], c[2], c[3], live and 255 or 90); roundFill(g, r[1], r[2], r[3], r[4], 4)
		g:SetColor(0, 0, 0, 255); g:SetPenWidth(1); roundRect(g, r[1], r[2], r[3], r[4], 4)
		g:SetColor(240, 240, 245, live and 255 or 110); g:SetPenWidth(1.5)
		text(g, label, r[1] + 8, r[2] + 6, 7)
		if live then self.hits[id] = r end
		bx = r[3] + 6
	end
	local nsel = 0
	for _, it in ipairs(items) do if self.sel[it.full] then nsel = nsel + 1 end end
	btn("all", "ALL", #items > 0)
	btn("none", "NONE", nsel > 0)
	if self.tab == "trash" then
		btn("restore", "RESTORE " .. nsel, nsel > 0, { 60, 130, 70 })
		btn("delforever", "DELETE " .. nsel .. " FOREVER", nsel > 0, { 170, 60, 60 })
		btn("empty", "EMPTY TRASH", #items > 0, { 120, 40, 40 })
	else
		btn("forget", "MOVE " .. nsel .. " TO TRASH", nsel > 0, { 170, 60, 60 })
	end
	local no = d and #d.orphans or 0
	if no > 0 then btn("cleanup", "CLEAN UP " .. no .. " LEFTOVER" .. (no > 1 and "S" or ""), true, { 120, 100, 40 }) end
	btn("refresh", "REFRESH", d ~= nil)
	if pages > 1 then
		local px = x1 + w - 8
		local function pbtn(id, label, live)
			local r = { px - 22, fy, px, fy + 18 }
			g:SetColor(80, 80, 90, live and 255 or 90); roundFill(g, r[1], r[2], r[3], r[4], 4)
			g:SetColor(240, 240, 245, live and 255 or 110); g:SetPenWidth(1.6); text(g, label, r[1] + 8, r[2] + 6, 7)
			if live then self.hits[id] = r end
			px = r[1] - 6
		end
		pbtn("next", ">", self.page < pages)
		local pl = self.page .. "/" .. pages
		g:SetColor(200, 200, 205, 255); g:SetPenWidth(1.3)
		text(g, pl, px - textWidth(pl, 7), fy + 6, 7)
		px = px - textWidth(pl, 7) - 6
		pbtn("prev", "<", self.page > 1)
	end
	-- the tile menu, drawn on top
	if self.menu then
		local mx, my = self.menu.x, self.menu.y
		local ih, mw = 18, 0
		for _, row in ipairs(self.menu.rows) do mw = math.max(mw, textWidth(row.label, 7) + 20) end
		local mh = #self.menu.rows * ih + 6
		if mx + mw > x1 + w then mx = x1 + w - mw end
		g:SetColor(245, 245, 248, 255); roundFill(g, mx, my, mx + mw, my + mh, 4)
		g:SetColor(0, 0, 0, 255); g:SetPenWidth(1); roundRect(g, mx, my, mx + mw, my + mh, 4)
		self.hits.menu = {}
		for i, row in ipairs(self.menu.rows) do
			local ry = my + 3 + (i - 1) * ih
			g:SetColor(row.danger and 170 or 25, row.danger and 40 or 25, row.danger and 40 or 30, 255); g:SetPenWidth(1.5)
			text(g, row.label, mx + 10, ry + 6, 7)
			table.insert(self.hits.menu, { r = { mx, ry, mx + mw, ry + ih }, row = row })
		end
		self.hits.menuBox = { mx, my, mx + mw, my + mh }
		h = math.max(h, my + mh - y1)
	end
	self.panel = { x1, y1, x1 + w, y1 + h }
	g:Pop()
end

function T:OnMouseDown(moho, e)
	local S = self.scale or 1
	local x, y = e.pt.x / S, e.pt.y / S
	local h = self.hits or {}
	local items = self:Items()
	local function redraw() pcall(function() e.view:DrawMe() end) end
	if self.closed then
		if inRect(h.open, x, y) then self.closed = false; redraw() end
		return
	end
	if inRect(h.close, x, y) then self.closed = true; self.menu = nil; redraw(); return end
	-- an open menu takes the click
	if self.menu then
		local menu = self.menu
		self.menu = nil
		for _, m in ipairs(h.menu or {}) do
			if inRect(m.r, x, y) then
				local row = menu.row and menu.row or nil
				if m.row.act == "add" then self:AddToTimeline(moho, menu.it, false)
				elseif m.row.act == "addref" then self:AddToTimeline(moho, menu.it, true)
				elseif m.row.act == "forget" then self:MoveToTrash(moho, { menu.it })
				elseif m.row.act == "restore" then self:Restore(moho, { menu.it })
				elseif m.row.act == "delforever" then self:AskDeleteForever(moho, { menu.it }) end
				redraw(); return
			end
		end
		redraw(); return
	end
	for _, t in ipairs(h.tiles or {}) do
		if inRect(t.r, x, y) and (isRight(e) or e.altKey or e.doubleClick) then
			if e.doubleClick and not (isRight(e) or e.altKey) then
				if not t.it.trashed then self:AddToTimeline(moho, t.it, false) end
				redraw(); return
			end
			local fr = string.format("%d", moho.frame)
			local rows
			if t.it.trashed then
				rows = { { label = "RESTORE", act = "restore" }, { label = "DELETE FOREVER", act = "delforever", danger = true } }
			elseif t.it.kind == "pose" then
				rows = { { label = "ADD TO TIMELINE (FRAME " .. fr .. ")", act = "add" }, { label = "MOVE TO TRASH", act = "forget", danger = true } }
			else
				rows = { { label = "ADD TO TIMELINE AS A COPY (FRAME " .. fr .. ")", act = "add" },
					{ label = "ADD TO TIMELINE AS A REFERENCE (FRAME " .. fr .. ")", act = "addref" },
					{ label = "MOVE TO TRASH", act = "forget", danger = true } }
			end
			self.menu = { x = x, y = y, it = t.it, rows = rows }
			redraw(); return
		end
	end
	for _, tab in ipairs({ "all", "pose", "riffle", "trash" }) do
		if inRect(h["tab_" .. tab], x, y) then
			if self.tab ~= tab then self.tab = tab; self.sel = {}; self.anchor = nil; self.page = 1 end
			redraw(); return
		end
	end
	if inRect(h.prev, x, y) then self.page = self.page - 1; redraw(); return end
	if inRect(h.next, x, y) then self.page = self.page + 1; redraw(); return end
	if inRect(h.all, x, y) then for _, it in ipairs(items) do self.sel[it.full] = true end; redraw(); return end
	if inRect(h.none, x, y) then self.sel = {}; redraw(); return end
	if inRect(h.refresh, x, y) then self.note = nil; self:Scan(moho); redraw(); return end
	if inRect(h.cleanup, x, y) then self:CleanUp(moho); redraw(); return end
	local function picked()
		local list = {}
		for _, it in ipairs(items) do if self.sel[it.full] then list[#list + 1] = it end end
		return list
	end
	if inRect(h.forget, x, y) then self:MoveToTrash(moho, picked()); redraw(); return end
	if inRect(h.restore, x, y) then self:Restore(moho, picked()); redraw(); return end
	if inRect(h.delforever, x, y) then self:AskDeleteForever(moho, picked()); redraw(); return end
	if inRect(h.empty, x, y) then self:AskDeleteForever(moho, items); redraw(); return end
	for _, t in ipairs(h.tiles or {}) do
		if inRect(t.r, x, y) then
			local full = t.it.full
			if e.shiftKey and self.anchor then
				if not e.ctrlKey then self.sel = {} end
				local a, b = math.min(self.anchor, t.idx), math.max(self.anchor, t.idx)
				for i = a, b do if items[i] then self.sel[items[i].full] = true end end
			elseif e.ctrlKey then
				if self.sel[full] then self.sel[full] = nil else self.sel[full] = true end
				self.anchor = t.idx
			else
				local only = self.sel[full] and next(self.sel, next(self.sel)) == nil
				self.sel = {}
				if not only then self.sel[full] = true end   -- a second click on the only selected tile clears it
				self.anchor = t.idx
			end
			redraw(); return
		end
	end
end

function T:AskForget(moho, list)
	do
		local names = {}
		for i, it in ipairs(list) do if i <= 10 then names[#names + 1] = it.name end end
		if #list > 10 then names[#names + 1] = "... and " .. (#list - 10) .. " more" end
		local np, nr = 0, 0
		for _, it in ipairs(list) do if it.kind == "pose" then np = np + 1 else nr = nr + 1 end end
		local parts = {}
		if np > 0 then parts[#parts + 1] = np .. " pose" .. (np > 1 and "s" or "") end
		if nr > 0 then parts[#parts + 1] = nr .. " riffle" .. (nr > 1 and "s" or "") end
		local info = table.concat(names, ", ")
		if np > 0 then info = info .. "\n\nFages already placed stay as they are. Riffles keep their own copy of each pose." end
		if nr > 0 then info = info .. "\n\nRiffle copies already on the Fimeline keep their keys. A riffle dropped in as a REFERENCE will stop playing." end
		if LM.GUI.Alert(LM.GUI.ALERT_QUESTION, "Forget " .. table.concat(parts, " and ") .. "?",
			info, nil, "Forget", "Cancel", nil) == 0 then
			self:Forget(moho, list)
		end
	end
end
function T:OnMouseMoved(moho, e) end
function T:OnMouseUp(moho, e) end

function T:DoLayout(moho, layout)
	layout:AddChild(LM.GUI.StaticText("Pose Library: click tiles to select (Ctrl adds, Shift range). Right-click (or Alt-click) a tile for its menu. Double-click adds it at the playhead. Trash keeps what you remove until you empty it."), LM.GUI.ALIGN_LEFT)
end
-- Moho calls this when the selection or document changes: read the library again
function T:UpdateWidgets(moho)
	pcall(function() self:Scan(moho) end)
	pcall(function() MOHO.Redraw() end)
end
