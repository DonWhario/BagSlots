-- BagSlots: muestra sobre el botón de la mochila las casillas libres y,
-- solo si el personaje es cazador, la cantidad de flechas y balas.

local C = C_Container
local GetNumSlots = (C and C.GetContainerNumSlots) or GetContainerNumSlots
local GetNumFree  = (C and C.GetContainerNumFreeSlots) or GetContainerNumFreeSlots
local GetItemInfoInstant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant

local CLASS_PROJECTILE = 6   -- clase de objeto "Proyectil"
local SUBCLASS_ARROW   = 2
local SUBCLASS_BULLET  = 3
local LOW_SLOTS = 5          -- amarillo con esta cantidad de casillas o menos
local LOW_AMMO  = 200        -- amarillo con esta cantidad de munición o menos

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99BagSlots|r: " .. msg)
end

local function IsHunter()
    local _, class = UnitClass("player")
    return class == "HUNTER"
end

-- Devuelve el ID y la cantidad del objeto de una casilla, o nil si está vacía.
local function GetSlotItem(bag, slot)
    if C and C.GetContainerItemInfo then
        local info = C.GetContainerItemInfo(bag, slot)
        if info then return info.itemID, info.stackCount or 1 end
        return nil
    end
    local _, count = GetContainerItemInfo(bag, slot)
    return GetContainerItemID(bag, slot), count or 1
end

-- Recorre la mochila (0) y las 4 bolsas (1-4). Las casillas de bolsas especiales
-- (carcaj, munición, fragmentos) no cuentan como libres, pero su munición sí se suma.
local function Scan()
    local r = { free = 0, total = 0, arrows = 0, bullets = 0, hunter = IsHunter() }
    for bag = 0, 4 do
        local slots = GetNumSlots(bag) or 0
        if slots > 0 then
            local free, family = GetNumFree(bag)
            if not family or family == 0 then
                r.total = r.total + slots
                r.free = r.free + (free or 0)
            end
            if r.hunter then
                for slot = 1, slots do
                    local itemID, count = GetSlotItem(bag, slot)
                    if itemID then
                        local _, _, _, _, _, class, subclass = GetItemInfoInstant(itemID)
                        if class == CLASS_PROJECTILE then
                            if subclass == SUBCLASS_ARROW then
                                r.arrows = r.arrows + count
                            elseif subclass == SUBCLASS_BULLET then
                                r.bullets = r.bullets + count
                            end
                        end
                    end
                end
            end
        end
    end
    r.ammo = r.arrows + r.bullets
    return r
end

local function SetLevelColor(text, value, low, r, g, b)
    if value == 0 then
        text:SetTextColor(1, 0.25, 0.25)
    elseif value <= low then
        text:SetTextColor(1, 0.82, 0)
    else
        text:SetTextColor(r, g, b)
    end
end

---------------------------------------------------------------------------
-- Cápsula: un número con fondo oscuro, borde dorado y extremos redondeados
---------------------------------------------------------------------------
local CAPSULE = "Interface\\AddOns\\BagSlots\\capsule.tga"

local function CreateCapsule(parent, height, font)
    local cap = CreateFrame("Frame", nil, parent)
    cap:SetHeight(height)

    local function Piece(u1, u2)
        local t = cap:CreateTexture(nil, "BACKGROUND")
        t:SetTexture(CAPSULE)
        t:SetTexCoord(u1, u2, 0, 1)
        -- Sin ajuste a píxeles, para que no se vean cortes entre las piezas.
        if t.SetSnapToPixelGrid then
            t:SetSnapToPixelGrid(false)
            t:SetTexelSnappingBias(0)
        end
        return t
    end
    -- Los extremos conservan su forma; solo se estira el centro.
    local left, middle, right = Piece(0, 0.25), Piece(0.25, 0.75), Piece(0.75, 1)
    left:SetPoint("TOPLEFT")
    left:SetPoint("BOTTOMLEFT")
    left:SetWidth(height / 2)
    right:SetPoint("TOPRIGHT")
    right:SetPoint("BOTTOMRIGHT")
    right:SetWidth(height / 2)
    middle:SetPoint("TOPLEFT", left, "TOPRIGHT")
    middle:SetPoint("BOTTOMRIGHT", right, "BOTTOMLEFT")

    local text = cap:CreateFontString(nil, "OVERLAY", font)
    text:SetPoint("CENTER")

    function cap:SetValue(label, value, low, r, g, b)
        text:SetText(label)
        SetLevelColor(text, value, low, r, g, b)
        self:SetWidth(math.max(height * 1.7, text:GetStringWidth() + height * 0.8))
    end
    return cap
end

---------------------------------------------------------------------------
-- Recuadro flotante opcional (/bagslots toggle)
---------------------------------------------------------------------------
local f = CreateFrame("Frame", "BagSlotsFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
f:SetWidth(120)
f:SetHeight(30)
f:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -200, 120)
if f.SetBackdrop then
    f:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    f:SetBackdropColor(0, 0, 0, 0.7)
end
f:SetMovable(true)
f:EnableMouse(true)
f:RegisterForDrag("LeftButton")
f:Hide()

-- Cada campo es una etiqueta seguida de su cápsula.
local fields = {}
for i = 1, 3 do
    local label = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    fields[i] = { label = label, cap = CreateCapsule(f, 16, "NumberFontNormalSmall") }
    fields[i].cap:SetPoint("LEFT", label, "RIGHT", 5, 0)
end

local function UpdateBox(s)
    local used, x = 0, 10
    local function Add(name, label, value, low, r, g, b)
        used = used + 1
        local field = fields[used]
        field.label:SetText(name)
        field.label:ClearAllPoints()
        field.label:SetPoint("LEFT", f, "LEFT", x, 0)
        field.label:Show()
        field.cap:SetValue(label, value, low, r, g, b)
        field.cap:Show()
        x = x + field.label:GetStringWidth() + 5 + field.cap:GetWidth() + 10
    end

    Add("Bolsas", s.free .. "/" .. s.total, s.free, LOW_SLOTS, 0.13, 1, 0.13)
    if s.hunter then
        if s.arrows > 0 then Add("Flechas", s.arrows, s.arrows, LOW_AMMO, 1, 1, 1) end
        if s.bullets > 0 then Add("Balas", s.bullets, s.bullets, LOW_AMMO, 1, 1, 1) end
        if s.ammo == 0 then Add("Munición", 0, 0, LOW_AMMO, 1, 1, 1) end
    end
    for i = used + 1, 3 do
        fields[i].label:Hide()
        fields[i].cap:Hide()
    end
    f:SetWidth(x)
end

f:SetScript("OnDragStart", function()
    if not BagSlotsDB.locked then f:StartMoving() end
end)
f:SetScript("OnDragStop", function()
    f:StopMovingOrSizing()
end)
f:SetScript("OnEnter", function()
    local s = Scan()
    GameTooltip:SetOwner(f, "ANCHOR_TOP")
    GameTooltip:AddLine("BagSlots")
    GameTooltip:AddLine("Libres: " .. s.free, 1, 1, 1)
    GameTooltip:AddLine("Usadas: " .. (s.total - s.free), 1, 1, 1)
    GameTooltip:AddLine("Total: " .. s.total, 1, 1, 1)
    if s.hunter then
        GameTooltip:AddLine("Flechas: " .. s.arrows, 1, 1, 1)
        GameTooltip:AddLine("Balas: " .. s.bullets, 1, 1, 1)
    end
    GameTooltip:Show()
end)
f:SetScript("OnLeave", function()
    GameTooltip:Hide()
end)

---------------------------------------------------------------------------
-- Cápsulas sobre el botón de la mochila
---------------------------------------------------------------------------
local slotsCap, ammoCap

local function AttachToButton()
    if slotsCap then return true end
    local button = MainMenuBarBackpackButton
    if not button then return false end
    -- Capa propia por encima del botón para que ningún borde o icono tape los números.
    local overlay = CreateFrame("Frame", nil, button)
    overlay:SetAllPoints(button)
    overlay:SetFrameLevel(button:GetFrameLevel() + 10)

    local height = math.min(18, math.max(12, button:GetHeight() * 0.36))
    local font = height >= 16 and "NumberFontNormal" or "NumberFontNormalSmall"
    slotsCap = CreateCapsule(overlay, height, font)
    slotsCap:SetPoint("BOTTOM", button, "BOTTOM", 0, 2)
    ammoCap = CreateCapsule(overlay, height, font)
    ammoCap:SetPoint("TOP", button, "TOP", 0, -2)
    ammoCap:Hide()

    -- El contador propio del juego, si existe, se oculta para no tener dos números.
    if MainMenuBarBackpackButtonCount then MainMenuBarBackpackButtonCount:SetAlpha(0) end
    return true
end

local function Update()
    local s = Scan()
    UpdateBox(s)
    if AttachToButton() then
        slotsCap:SetValue(s.free, s.free, LOW_SLOTS, 0.13, 1, 0.13)
        if s.hunter then
            ammoCap:SetValue(s.ammo, s.ammo, LOW_AMMO, 1, 1, 1)
            ammoCap:Show()
        else
            ammoCap:Hide()
        end
    end
    return s
end

---------------------------------------------------------------------------
-- Eventos
---------------------------------------------------------------------------
BagSlotsDB = BagSlotsDB or {}

local events = CreateFrame("Frame")
events:RegisterEvent("VARIABLES_LOADED")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("BAG_UPDATE")
events:SetScript("OnEvent", function(_, event)
    if event == "VARIABLES_LOADED" then
        if BagSlotsDB.showFrame then f:Show() end
    elseif event == "PLAYER_ENTERING_WORLD" and not AttachToButton() then
        Print("no encontré el botón de la mochila (¿usas otra interfaz?). Usa /bagslots toggle.")
    end
    Update()
end)

---------------------------------------------------------------------------
-- Comandos
---------------------------------------------------------------------------
SLASH_BAGSLOTS1 = "/bagslots"
SLASH_BAGSLOTS2 = "/bs"
SlashCmdList["BAGSLOTS"] = function(msg)
    msg = string.lower(msg or "")
    if msg == "lock" then
        BagSlotsDB.locked = true
        Print("marco bloqueado.")
    elseif msg == "unlock" then
        BagSlotsDB.locked = false
        Print("marco desbloqueado.")
    elseif msg == "reset" then
        f:ClearAllPoints()
        f:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -200, 120)
        Print("posición restablecida.")
    elseif msg == "toggle" then
        if f:IsShown() then
            f:Hide(); BagSlotsDB.showFrame = false
        else
            f:Show(); BagSlotsDB.showFrame = true
        end
    else
        local s = Update()
        Print("casillas libres: " .. s.free .. "/" .. s.total)
        if s.hunter then
            Print("flechas: " .. s.arrows .. ", balas: " .. s.bullets)
        end
        Print("comandos: /bagslots toggle (recuadro flotante) | lock | unlock | reset")
    end
end
