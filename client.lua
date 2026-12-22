local dummies = {}
local popups = {}
local IMMORTAL_HP = 10000

local function loadModel(modelName)
    local hash = type(modelName) == 'number' and modelName or GetHashKey(modelName)
    if not IsModelInCdimage(hash) then
        print('^1[hy_trainingdummy] Model not found: ' .. tostring(modelName) .. ' -> fallback to a_m_m_business_01^7')
        hash = GetHashKey('a_m_m_business_01')
    end
    RequestModel(hash)
    local timeout = GetGameTimer() + 5000
    while not HasModelLoaded(hash) and GetGameTimer() < timeout do
        Wait(10)
    end
    return HasModelLoaded(hash) and hash or nil
end

local function loadAnimDict(dict)
    if HasAnimDictLoaded(dict) then return true end
    RequestAnimDict(dict)
    local timeout = GetGameTimer() + 3000
    while not HasAnimDictLoaded(dict) and GetGameTimer() < timeout do
        Wait(10)
    end
    return HasAnimDictLoaded(dict)
end

local function playPainkillerAnim(ped)
    local animCfg = Config.PainkillerAnim
    if animCfg and loadAnimDict(animCfg.dict) then
        TaskPlayAnim(ped, animCfg.dict, animCfg.anim, 8.0, -8.0, -1, 1, 0, false, false, false)
    end
end

local function deleteDummy(index)
    local d = dummies[index]
    if d and d.ped and DoesEntityExist(d.ped) then
        DeleteEntity(d.ped)
    end
    dummies[index] = nil
end

local function spawnDummy(index)
    deleteDummy(index)

    local cfg = Config.Dummies[index]
    if not cfg then return end

    local hash = loadModel(Config.PedModel)
    if not hash then return end

    local x, y, z, h = cfg.coords.x, cfg.coords.y, cfg.coords.z, cfg.coords.w
    local foundGround, groundZ = GetGroundZFor_3dCoord(x, y, z + 1.5, false)
    local spawnZ = (foundGround and math.abs(groundZ - z) < 3.0) and groundZ or (z - 1.0)

    local ped = CreatePed(4, hash, x, y, spawnZ, h, false, false)
    if not DoesEntityExist(ped) then return end

    SetEntityCoordsNoOffset(ped, x, y, spawnZ + 1.0, false, false, false)
    SetEntityAsMissionEntity(ped, true, true)
    SetPedDefaultComponentVariation(ped)
    if hash == GetHashKey('mp_m_freemode_01') or hash == GetHashKey('mp_f_freemode_01') then
        SetPedHeadBlendData(ped, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, false)
    end
    SetEntityHeading(ped, h)

    local mode = cfg.mode or 'stand'
    local maxHp = (mode == 'immortal') and IMMORTAL_HP or Config.MaxHealth

    SetPedMaxHealth(ped, maxHp)
    SetEntityHealth(ped, maxHp)
    SetPedArmour(ped, 0)

    -- ไม่ให้วิ่งหนี / ไม่ให้สวนกลับ
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetPedFleeAttributes(ped, 0, false)
    SetPedCombatAttributes(ped, 17, true)
    SetPedCombatAttributes(ped, 46, false)
    SetPedDropsWeaponsWhenDead(ped, false)

    if mode == 'immortal' then
        -- ยืนแข็ง ไม่กระเด็น ไม่ล้ม ไม่ติด critical KO ตีไม่ตาย (แต่ยังรับดาเมจเพื่อโชว์ตัวเลขได้)
        SetPedSuffersCriticalHits(ped, false)
        FreezeEntityPosition(ped, true)
        SetPedCanRagdoll(ped, false)
        SetPedCanRagdollFromPlayerImpact(ped, false)
        SetPedRagdollOnCollision(ped, false)
        SetPedConfigFlag(ped, 281, true)
        TaskStandStill(ped, -1)
    elseif mode == 'painkiller' then
        SetPedSuffersCriticalHits(ped, true)
        SetPedCanRagdollFromPlayerImpact(ped, true)
        playPainkillerAnim(ped)
    else
        SetPedSuffersCriticalHits(ped, true)
        SetPedCanRagdollFromPlayerImpact(ped, true)
        TaskStandStill(ped, -1)
    end

    SetModelAsNoLongerNeeded(hash)

    dummies[index] = {
        ped = ped,
        label = cfg.label,
        mode = mode,
        coords = cfg.coords,
        lastHp = maxHp,
        lastHitTime = 0,
        deadAt = 0,
    }
end

local function drawText3D(x, y, z, text, r, g, b, scale)
    local onScreen, sx, sy = World3dToScreen2d(x, y, z)
    if not onScreen then return end
    SetTextScale(scale or 0.34, scale or 0.34)
    SetTextFont(4)
    SetTextProportional(true)
    SetTextColour(r or 255, g or 255, b or 255, 235)
    SetTextOutline()
    SetTextCentre(true)
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(sx, sy)
end

local function drawHealthBar3D(x, y, z, hp, maxHp)
    local onScreen, sx, sy = World3dToScreen2d(x, y, z)
    if not onScreen then return end

    local displayMax = math.max(1, maxHp - 100)
    local displayHp = math.max(0, hp - 100)
    local ratio = math.min(1.0, displayHp / displayMax)

    local w, h = 0.045, 0.0065
    DrawRect(sx, sy, w + 0.003, h + 0.004, 14, 18, 24, 210)
    local r, g, b = 103, 212, 200
    if ratio < 0.35 then
        r, g, b = 248, 113, 113
    elseif ratio < 0.65 then
        r, g, b = 250, 204, 21
    end
    if ratio > 0 then
        local fillW = w * ratio
        DrawRect(sx - (w - fillW) * 0.5, sy, fillW, h, r, g, b, 240)
    end
end

-- ลูปจัดการ Spawn / ตรวจจับดาเมจ / วนท่าปั้มยา / Respawn
CreateThread(function()
    while true do
        local playerCoords = GetEntityCoords(PlayerPedId())
        local now = GetGameTimer()
        local anyNear = false

        for i, cfg in ipairs(Config.Dummies) do
            local dist = #(playerCoords - vector3(cfg.coords.x, cfg.coords.y, cfg.coords.z))
            if dist <= Config.SpawnRadius then
                anyNear = true
                local d = dummies[i]
                if not d or not DoesEntityExist(d.ped) then
                    spawnDummy(i)
                else
                    local hp = GetEntityHealth(d.ped)

                    if d.mode == 'immortal' then
                        -- โหมดยืนแข็ง ตีไม่ตาย: อ่านดาเมจแล้วรีเลือดกลับทันที + กันล้ม/นอนค้าง
                        if hp < IMMORTAL_HP then
                            local dmg = IMMORTAL_HP - math.max(0, hp)
                            if dmg > 0 then
                                local pc = GetEntityCoords(d.ped)
                                table.insert(popups, {
                                    x = pc.x + (math.random(-20, 20) / 100.0),
                                    y = pc.y + (math.random(-20, 20) / 100.0),
                                    z = pc.z + 1.15,
                                    text = ('-%d'):format(dmg),
                                    isCrit = dmg >= 35,
                                    created = now,
                                    duration = 900,
                                })
                            end
                            SetEntityHealth(d.ped, IMMORTAL_HP)
                            d.lastHp = IMMORTAL_HP
                        end
                        local pedDist = #(GetEntityCoords(d.ped) - vector3(cfg.coords.x, cfg.coords.y, cfg.coords.z))
                        if IsEntityDead(d.ped) or IsPedFatallyInjured(d.ped) or IsPedRagdoll(d.ped) or IsPedFalling(d.ped) or pedDist > 1.2 then
                            spawnDummy(i)
                        end
                    else
                        -- โหมดปกติ (stand / painkiller)
                        local isDead = IsEntityDead(d.ped) or hp <= 100

                        if hp < d.lastHp then
                            local dmg = d.lastHp - math.max(100, hp)
                            if dmg > 0 then
                                local pc = GetEntityCoords(d.ped)
                                table.insert(popups, {
                                    x = pc.x + (math.random(-20, 20) / 100.0),
                                    y = pc.y + (math.random(-20, 20) / 100.0),
                                    z = pc.z + 1.15,
                                    text = ('-%d'):format(dmg),
                                    isCrit = dmg >= 35,
                                    created = now,
                                    duration = 900,
                                })
                                d.lastHitTime = now
                            end
                            d.lastHp = math.max(100, hp)
                        end

                        -- ถ้าเป็นหุ่นท่าปั้มยาและยังไม่ตาย/ไม่ล้ม ให้วนท่าปั้มยาต่อ
                        if not isDead and d.mode == 'painkiller' and not IsPedRagdoll(d.ped) then
                            if not IsEntityPlayingAnim(d.ped, Config.PainkillerAnim.dict, Config.PainkillerAnim.anim, 3) then
                                playPainkillerAnim(d.ped)
                            end
                        end

                        local pedDistFromOrigin = #(GetEntityCoords(d.ped) - vector3(cfg.coords.x, cfg.coords.y, cfg.coords.z))
                        if isDead then
                            if d.deadAt == 0 then
                                d.deadAt = now
                            elseif (now - d.deadAt) >= Config.RespawnDelay then
                                spawnDummy(i)
                            end
                        elseif pedDistFromOrigin > Config.MaxDriftDistance then
                            spawnDummy(i)
                        elseif Config.AutoHealSeconds > 0 and d.lastHitTime > 0 and hp < Config.MaxHealth and (now - d.lastHitTime) >= (Config.AutoHealSeconds * 1000) then
                            SetEntityHealth(d.ped, Config.MaxHealth)
                            d.lastHp = Config.MaxHealth
                            d.lastHitTime = 0
                        end
                    end
                end
            else
                if dummies[i] then
                    deleteDummy(i)
                end
            end
        end

        Wait(anyNear and 100 or 1000)
    end
end)

-- ลูปวาดหลอดเลือด 3D + ตัวเลขดาเมจลอยขึ้น
CreateThread(function()
    while true do
        local playerCoords = GetEntityCoords(PlayerPedId())
        local now = GetGameTimer()
        local drew = false

        for _, d in pairs(dummies) do
            if d and d.ped and DoesEntityExist(d.ped) then
                local pc = GetEntityCoords(d.ped)
                if #(playerCoords - pc) <= 22.0 then
                    drew = true
                    if d.mode == 'immortal' then
                        drawText3D(pc.x, pc.y, pc.z + 1.12, d.label .. ' [INF]', 103, 212, 200, 0.30)
                    else
                        local hp = GetEntityHealth(d.ped)
                        local displayHp = math.max(0, hp - 100)
                        local displayMax = math.max(1, Config.MaxHealth - 100)
                        if IsEntityDead(d.ped) or hp <= 100 then
                            drawText3D(pc.x, pc.y, pc.z + 1.05, 'K.O.', 248, 113, 113, 0.38)
                        else
                            drawHealthBar3D(pc.x, pc.y, pc.z + 1.08, hp, Config.MaxHealth)
                            drawText3D(pc.x, pc.y, pc.z + 1.18, ('%s  [%d/%d]'):format(d.label, displayHp, displayMax), 238, 243, 247, 0.28)
                        end
                    end
                end
            end
        end

        for i = #popups, 1, -1 do
            local p = popups[i]
            local elapsed = now - p.created
            if elapsed >= p.duration then
                table.remove(popups, i)
            else
                drew = true
                local lift = (elapsed / p.duration) * 0.55
                if p.isCrit then
                    drawText3D(p.x, p.y, p.z + lift, p.text .. ' CRIT!', 250, 204, 21, 0.44)
                else
                    drawText3D(p.x, p.y, p.z + lift, p.text, 248, 113, 113, 0.36)
                end
            end
        end

        Wait(drew and 0 or 300)
    end
end)

RegisterCommand('resetdummy', function()
    for i = 1, #Config.Dummies do
        spawnDummy(i)
    end
    TriggerEvent('chat:addMessage', {
        color = { 103, 212, 200 },
        args = { 'TRAINING', 'รีเซ็ตหุ่นซ้อมทั้งหมดเรียบร้อยแล้ว' }
    })
end, false)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for i = 1, #Config.Dummies do
        deleteDummy(i)
    end
end)
