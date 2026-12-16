-- NexUI | Elements/ConfigManager | AddConfigManager (panel simpan/muat/hapus/auto-load).
local NX = ...

local Elements, Library, fsOk = NX.Elements, NX.Library, NX.fsOk

-- Panel Config siap pakai: nama, daftar, Simpan / Muat / Hapus / Auto-load
function Elements:AddConfigManager(o)
	o = o or {}
	local W = self.Window
	if not fsOk() then
		self:AddParagraph({
			Title = "Config",
			Content = "Executor ini tidak mendukung writefile/readfile, jadi config tidak bisa disimpan.",
		})
		return nil
	end
	local selected
	local nameBox = self:AddTextBox({ Name = "Nama config", Placeholder = "mis. legit" })
	local list = self:AddDropdown({
		Name = "Config tersimpan",
		Options = Library:GetConfigs(),
		Callback = function(v)
			selected = v
			nameBox:Set(v)
		end,
	})
	local function currentName()
		local n = nameBox:Get()
		if n == "" then
			n = selected or ""
		end
		return n
	end
	local function done(ok, msg)
		W:Notify({ Title = "Config", Content = msg, Type = ok and "Success" or "Error", Duration = 3 })
	end
	self:AddButton({
		Name = "Simpan",
		Callback = function()
			local n = currentName()
			local ok, err = Library:SaveConfig(n)
			done(ok, ok and ("Disimpan: " .. n) or tostring(err))
			if ok then
				list:Refresh(Library:GetConfigs())
			end
		end,
	})
	self:AddButton({
		Name = "Muat",
		Callback = function()
			local n = currentName()
			local ok, res = Library:LoadConfig(n)
			done(ok, ok and ("Dimuat: " .. n .. " (" .. tostring(res) .. " opsi)") or tostring(res))
		end,
	})
	self:AddButton({
		Name = "Hapus",
		Callback = function()
			local n = currentName()
			self.Window:Dialog({
				Title = "Hapus config?",
				Content = "Config \"" .. n .. "\" akan dihapus permanen.",
				Buttons = {
					{ Name = "Batal" },
					{
						Name = "Hapus",
						Callback = function()
							local ok, err = Library:DeleteConfig(n)
							done(ok, ok and ("Dihapus: " .. n) or tostring(err))
							list:Refresh(Library:GetConfigs())
						end,
					},
				},
			})
		end,
	})
	self:AddButton({
		Name = "Jadikan auto-load",
		Callback = function()
			local n = currentName()
			if n == "" then
				done(false, "pilih atau ketik nama config dulu")
				return
			end
			local ok = Library:SetAutoLoad(n)
			done(ok and true or false, ok and ("Auto-load: " .. n) or "gagal menyimpan")
		end,
	})
	return { Refresh = function()
		list:Refresh(Library:GetConfigs())
	end }
end
