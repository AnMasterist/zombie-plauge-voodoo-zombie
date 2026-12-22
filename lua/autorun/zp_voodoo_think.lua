ZP_VOODOO_LIST = {}

if SERVER then
    util.AddNetworkString("zp_vd_ef_scrn")
    util.AddNetworkString("zp_vd_ef_scrn_heal")
end

hook.Add("Think", "zp_voodoo_think_timer", function ()
    for key_voodoo, ply_voodoo in pairs(ZP_VOODOO_LIST) do
        if ply_voodoo[1] and ply_voodoo[2] and ply_voodoo[2] < CurTime() then
            ply_voodoo[1]:SetLight(nil)
            ZP_VOODOO_LIST[key_voodoo] = nil
        end
        if ply_voodoo[1] and ply_voodoo[3] < CurTime() and SERVER then
            local ply = ply_voodoo[1]
            for _, ply_other in player.Iterator() do
                if ply:GetPos():DistToSqr(ply_other:GetPos()) < 160000 then
                    ply_other:SetHealth(math.Clamp(ply_other:Health()+400, 0, ply_other:GetMaxHealth()))
                    if ply_other:IsHuman() then
                        timer.Simple(0.3, function ()
                            net.Start("zp_vd_ef_scrn")
                            net.WriteUInt(6, 3)
                            net.Send(ply_other)
                        end)
                    end
                    if ply_other:IsZombie() then
                        timer.Simple(0.2, function ()
                            net.Start("zp_vd_ef_scrn_heal")
                            net.WriteUInt(6, 3)
                            net.Send(ply_other)
                        end)
                    end
                end
            end
            ply_voodoo[3] = CurTime() + 4
        end
    end
end)

hook.Add("EntityTakeDamage", "zp_voodoo_think", function (trgt, dmg)
    for _, ply_voodoo in pairs(ZP_VOODOO_LIST) do
        if not ply_voodoo[1] or not ply_voodoo[2] then return end
        -- print(trgt, trgt:GetPos():DistToSqr(ply_voodoo[1]:GetPos()), ply_voodoo[1] == trgt or (trgt:IsPlayer() and trgt:IsZombie() ) and
        -- trgt:GetPos():DistToSqr(ply_voodoo[1]:GetPos()) < 160000)
        if ply_voodoo[1] == trgt or ( (trgt:IsPlayer() and trgt:IsZombie() ) and trgt:GetPos():DistToSqr(ply_voodoo[1]:GetPos()) < 160000 ) then
            dmg:ScaleDamage(0.5)
        end
    end
end)

if CLIENT then
    net.Receive("zp_vd_ef_scrn", function (len, ply)
        LocalPlayer().effect_scrn = CurTime() + net.ReadUInt(3)
    end)
    net.Receive("zp_vd_ef_scrn_heal", function (len, ply)
        LocalPlayer().effect_scrn_heal = CurTime() + net.ReadUInt(3)
        print("HELLO")
    end)
    local rt = GetRenderTargetEx("ScreenOverlay_RT", ScrW(), ScrH(), RT_SIZE_FULL_FRAME_BUFFER, MATERIAL_RT_DEPTH_NONE, bit.bor(4, 8, 256, 512), 0, IMAGE_FORMAT_RGBA8888)
    local mat = CreateMaterial("ScreenOverlay_Mat", "UnlitGeneric", {["$basetexture"] = rt:GetName(), ["$vertexcolor"] = 1, ["$ignorez"] = 1, ["$nocull"] = 1})
    mat:SetTexture("$basetexture", rt)

    local lastFrame = -1

    local function DrawScreenOverlay(col, x, y, w, h)
        col = col or color_white
        local a = col.a or 255
        if a <= 0 then return end
        local f = FrameNumber()
        if f ~= lastFrame then
            render.CopyRenderTargetToTexture(rt)
            lastFrame = f
        end
        x, y, w, h = x or 0, y or 0, w or ScrW(), h or ScrH()
        local k = a / 255
        cam.Start2D()
            surface.SetDrawColor(0, 0, 0, a)
            surface.DrawRect(x, y, w, h)
            render.OverrideBlend(true, BLEND_ONE, BLEND_ONE, BLENDFUNC_ADD)
            surface.SetMaterial(mat)
            surface.SetDrawColor(col.r * k, col.g * k, col.b * k, 255)
            surface.DrawTexturedRect(x, y, w, h)
            render.OverrideBlend(false)
        cam.End2D()
    end
    local mat_heal = Material("vgui/white_additive_vignette")
    hook.Add("RenderScreenspaceEffects", "MyOverlay", function()
        local Locl_ply = LocalPlayer()
        local sw, sh = ScrW(), ScrH()
        if Locl_ply.effect_scrn_heal and Locl_ply.effect_scrn_heal > CurTime() then
            -- print(Locl_ply.effect_scrn_heal)
            surface.SetMaterial(mat_heal)
            surface.SetDrawColor(0, 255, 0, 255)
            surface.DrawTexturedRect(0, 0, sw, sh)
        end
        if Locl_ply.effect_scrn and Locl_ply.effect_scrn > CurTime() then
            local LoopTime_vd = (math.cos((CurTime()*20)+math.pi) + 81)/80
            local LoopTime_vd_2 = (math.cos( ((CurTime()*5))-1)+ 41)/40
            local LoopTime_vd_alpha = (math.cos(CurTime())+1)/2
            -- print(LoopTime_vd)
            local alpha_gen = 100
            -- print(LoopTime_vd, LoopTime_vd_alpha)
            DrawScreenOverlay(Color(255, 0, 0, 200*LoopTime_vd_alpha), sw-(sw*LoopTime_vd), sh-(sh*LoopTime_vd), sw*LoopTime_vd, sh*LoopTime_vd)
            DrawScreenOverlay(Color(200, 0, 50, 150*LoopTime_vd_alpha), sw-(sw*LoopTime_vd_2), sh-(sh*LoopTime_vd_2), sw*LoopTime_vd_2, sh*LoopTime_vd_2)
            -- DrawScreenOverlay(Color(255, 0, 0, 100), 0, 0, sw, sh)
        end
    end)
end