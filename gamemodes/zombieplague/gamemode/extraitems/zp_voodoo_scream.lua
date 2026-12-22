ExtraItem.ID = "ZPZombieVoodoo"
ExtraItem.Name = "ExtraItemZombieVoodooName"
ExtraItem.Price = 1
ExtraItem.Type = ITEM_ZOMBIE
ExtraItem.Order = 20
function ExtraItem:OnBuy(ply)
	ply:EmitSound("ambient/creatures/town_zombie_call1.wav")
	ply:SetLight(Color(0, 255, 0))
	ZP_VOODOO_LIST[ply:EntIndex()] = {ply, CurTime() + 8, CurTime()}
	-- for _, ply_other in player.Iterator() do
	-- 	if ply:GetPos():DistToSqr(ply_other:GetPos()) < 360000 then
	-- 		if ply_other:IsHuman() and ply_other ~= ply then
	-- 			timer.Simple(0.3, function ()
	-- 				net.Start("zp_vd_ef_scrn")
	-- 				net.WriteUInt(6, 3)
	-- 				net.Send(ply_other)
	-- 			end)
	-- 		end
	-- 		if ply_other:IsZombie() then
	-- 			timer.Simple(0.4, function ()
	-- 				net.Start("zp_vd_ef_scrn_heal")
	-- 				net.WriteUInt(6, 3)
	-- 				net.Send(ply_other)
	-- 			end)
	-- 		end
	-- 	end
	-- end
end
function ExtraItem:CanBuy(ply)
	return ply:Alive()
end