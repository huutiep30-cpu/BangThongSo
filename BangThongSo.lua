if not game:IsLoaded() then game.Loaded:Wait() end

local function sv(n) return game:GetService(n) end
local Players, RunService, UIS = sv("Players"), sv("RunService"), sv("UserInputService")
local Stats, Http, Tween, TextService = sv("Stats"), sv("HttpService"), sv("TweenService"), sv("TextService")

-- Ảnh (không bắt buộc): máy mới thì chép 2 chuỗi từ script cũ vào đây
local ANH_B64 = ""
local NEN_B64 = ""

local player = Players.LocalPlayer
local TEN_SCRIPT, TEN_LUU = "BangThongSo.lua", "BangThongSo_" .. player.UserId .. ".json"
local batDau = os.time()
local env = getgenv and getgenv() or _G
if env.TatBangThongSo then pcall(env.TatBangThongSo) end

-- ===== LƯU / ĐỌC =====
local caiDat = {ghiChu = "", co = 18, rong = 260, cao = 440, xs = 0, x = 10, ys = 0.1, y = 0, thuNho = false, mo = 0.5,
	hien = {}, tach = false, gx = 290, gy = 80, grong = 260, gcao = 240, an = false, hieuUng = true, video = true,
	mauChu = 1, mauVienChu = 8, mauKhung = 1, coTS = 13, sx = 300, sy = 40, srong = 320, scao = 420, sto = false,
	dayVien = 1.5, pb = 1}
local coFile = writefile and readfile and isfile
local fileDoc = TEN_LUU
if coFile and not isfile(TEN_LUU) then fileDoc = "BangThongSo.json" end
if coFile and isfile(fileDoc) then
	local ok, data = pcall(function() return Http:JSONDecode(readfile(fileDoc)) end)
	if ok and type(data) == "table" then
		for k, v in data do
			if type(v) == type(caiDat[k]) then caiDat[k] = v end
		end
	end
end
if caiDat.pb < 2 and caiDat.mauChu == caiDat.mauVienChu then
	caiDat.mauVienChu = caiDat.mauChu == 8 and 1 or 8
end
caiDat.an, caiDat.thuNho = false, false

-- Danh sách mục: {khóa, tên, bật sẵn}
local DANH_SACH = {
	{"daChoi", "Thời gian chơi", true}, {"fps", "FPS", true}, {"ping", "Ping", true}, {"ram", "Bộ nhớ", true},
	{"the", "Thẻ người chơi (ảnh)", true}, {"ten", "Tên tài khoản"}, {"id", "ID"}, {"tuoi", "Tuổi acc"},
	{"premium", "Loại tài khoản"}, {"team", "Đội"}, {"mau", "Máu"}, {"tocdo", "Tốc độ / Nhảy"},
	{"vitri", "Vị trí"}, {"leader", "Chỉ số trong game"}, {"nguoi", "Số người chơi"}, {"map", "Place ID"},
	{"job", "Mã server"}, {"gio", "Giờ"}, {"trangThai", "Trạng thái lưu / hop"},
}
if caiDat.pb < 4 then -- đặt mặc định mới một lần, sau đó giữ lựa chọn của bạn
	caiDat.hien = {}
	for _, m in DANH_SACH do caiDat.hien[m[1]] = m[3] == true end
	caiDat.pb = 4
end

local canLuu = false
local function luu()
	canLuu = false
	if coFile then pcall(function() writefile(TEN_LUU, Http:JSONEncode(caiDat)) end) end
end

-- ===== TỰ CHẠY LẠI KHI CHUYỂN SERVER =====
local queue = queue_on_teleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)
local coScript = coFile and isfile(TEN_SCRIPT)
if queue and coScript and not env.DaXepHangBTS then
	env.DaXepHangBTS = true
	queue(string.format("if not game:IsLoaded() then game.Loaded:Wait() end loadstring(readfile(%q))()", TEN_SCRIPT))
end
local trangThaiHop = not queue and "🔁 Tự chạy khi hop: cần dùng autoexec"
	or not coScript and ("🔁 Thiếu file " .. TEN_SCRIPT .. " trong workspace")
	or "🔁 Tự chạy khi hop: bật"

-- ===== HÀM GIAO DIỆN =====
local trang, NEN = Color3.new(1, 1, 1), Color3.fromRGB(18, 18, 28)
local XAM, XAM_RE = Color3.fromRGB(55, 55, 70), Color3.fromRGB(60, 60, 72)
local XANH, CYAN, TIM = Color3.fromRGB(70, 130, 255), Color3.fromRGB(90, 220, 255), Color3.fromRGB(150, 80, 255)
local O_TOI = Color3.fromRGB(35, 35, 52)
local mauGojo = ColorSequence.new({
	ColorSequenceKeypoint.new(0, CYAN), ColorSequenceKeypoint.new(0.5, TIM), ColorSequenceKeypoint.new(1, CYAN),
})
local F, FD = UDim2.fromOffset, Enum.Font.GothamBold

local function tao(loai, cha, props)
	local o = Instance.new(loai)
	for k, v in props do o[k] = v end
	o.Parent = cha
	return o
end
local function boGoc(o, r)
	tao("UICorner", o, {CornerRadius = r or UDim.new(0, 8)})
	return o
end
local function tron(o) return boGoc(o, UDim.new(1, 0)) end
local function taoNut(cha, pos, size, text)
	return boGoc(tao("TextButton", cha, {
		Position = pos, Size = size, Text = text, TextSize = 15, Font = FD,
		TextColor3 = trang, BackgroundColor3 = Color3.fromRGB(45, 45, 65),
	}))
end
local function nhan(cha, text, size, co, mau)
	return tao("TextLabel", cha, {
		Size = size, BackgroundTransparency = 1, Text = text, Font = Enum.Font.Gotham,
		TextSize = co, TextColor3 = mau, TextXAlignment = Enum.TextXAlignment.Left,
	})
end
local function nutWin(cha, cachPhai, mauRe)
	local n = boGoc(tao("TextButton", cha, {
		Position = UDim2.new(1, -cachPhai, 0, 6), Size = F(30, 28), BackgroundColor3 = mauRe,
		BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
	}), UDim.new(0, 4))
	n.MouseEnter:Connect(function() n.BackgroundTransparency = 0 end)
	n.MouseLeave:Connect(function() n.BackgroundTransparency = 1 end)
	return n
end
local function vach(cha, x, y, rong, cao, xoayGoc)
	return tao("Frame", cha, {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, x, 0.5, y), Size = F(rong, cao),
		Rotation = xoayGoc or 0, BackgroundColor3 = trang, BorderSizePixel = 0,
	})
end
local function oVuong(cha, x, y, co)
	local o = vach(cha, x, y, co, co)
	o.BackgroundTransparency = 1
	tao("UIStroke", o, {Thickness = 1, Color = trang})
	return o
end
local function nutX(cha)
	local n = nutWin(cha, 34, Color3.fromRGB(196, 43, 28))
	vach(n, 0, 0, 13, 1, 45)
	vach(n, 0, 0, 13, 1, -45)
	return n
end

-- ===== BẢNG CHÍNH =====
local gui = tao("ScreenGui", player:WaitForChild("PlayerGui"), {
	ResetOnSpawn = false, Name = "BangThongSo", DisplayOrder = 100, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
local xoay = {}
local function taoCuaSo(props)
	props.BackgroundColor3 = props.BackgroundColor3 or NEN
	props.Active = true
	local f = boGoc(tao("Frame", gui, props))
	local v = tao("UIStroke", f, {Thickness = 2, Color = trang})
	table.insert(xoay, tao("UIGradient", v, {Color = mauGojo}))
	return f
end
local function taoTieuDe(cha, x, y, tru, text, co)
	return tao("TextLabel", cha, {
		Position = F(x, y), Size = UDim2.new(1, -tru, 0, 28), BackgroundTransparency = 1, Active = true,
		Text = text, Font = FD, TextSize = co, TextColor3 = trang, TextXAlignment = Enum.TextXAlignment.Left,
	})
end
local function taoTayKeo(cha, co)
	return taoNut(cha, UDim2.new(1, -co - 2, 1, -co - 2), F(co, co), "◢")
end

local khung = taoCuaSo({Position = UDim2.new(caiDat.xs, caiDat.x, caiDat.ys, caiDat.y)})
local tieuDe = taoTieuDe(khung, 12, 6, 144, "∞ THÔNG SỐ", 13)
local nutDong = nutX(khung)
local nutAn = nutWin(khung, 98, XAM_RE)
local hinhThu, hinhMo = vach(nutAn, 0, 0, 11, 1), oVuong(nutAn, 0, 0, 9)
local nutTach = nutWin(khung, 66, XAM_RE)
oVuong(nutTach, 2, -2, 8)
oVuong(nutTach, -2, 2, 8)
local nutCaiDat = taoNut(khung, UDim2.new(1, -130, 0, 6), F(30, 28), "")
nutCaiDat.BackgroundTransparency = 1
for _, y in {-5, 0, 5} do vach(nutCaiDat, 0, y, 14, 2) end

local nutMoLai = boGoc(tao("TextButton", gui, {
	Position = UDim2.new(0, 10, 0.45, 0), Size = F(42, 42), BackgroundColor3 = Color3.fromRGB(30, 30, 40),
	Text = "📊", TextSize = 20, Visible = false,
}))

-- ===== ẢNH =====
local function giaiMa(chuoi)
	local bang = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	local ra, so, bit = {}, 0, 0
	for i = 1, #chuoi do
		local v = string.find(bang, chuoi:sub(i, i), 1, true)
		if v then
			so = so * 64 + v - 1
			bit += 6
			if bit >= 8 then
				bit -= 8
				table.insert(ra, string.char(so // 2 ^ bit))
				so %= 2 ^ bit
			end
		end
	end
	return table.concat(ra)
end
local layAnh = getcustomasset or getsynasset
local function anhTuFile(ten, b64)
	if not (layAnh and isfile) then return nil end
	local ok, kq = pcall(function()
		if b64 ~= "" and writefile then writefile(ten, giaiMa(b64)) end
		if isfile(ten) then return layAnh(ten) end
		return nil
	end)
	return ok and kq or nil
end
local anhNut = anhTuFile("BangThongSo_icon.jpg", ANH_B64)
if anhNut then
	boGoc(tao("ImageLabel", nutMoLai, {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = anhNut}))
	nutMoLai.Text = ""
end

local than = tao("Frame", khung, {Position = F(0, 40), Size = UDim2.new(1, 0, 1, -40), BackgroundTransparency = 1})
local function taoCuon(cha, props)
	props.BackgroundTransparency = props.BackgroundTransparency or 1
	props.BorderSizePixel = 0
	props.ScrollBarThickness = 4
	props.CanvasSize = UDim2.new()
	props.AutomaticCanvasSize = Enum.AutomaticSize.Y
	props.ScrollingDirection = Enum.ScrollingDirection.Y
	return tao("ScrollingFrame", cha, props)
end
local cuonSo = taoCuon(than, {Position = F(10, 0)})
local thongSo = tao("TextLabel", cuonSo, {
	Size = UDim2.new(1, -6, 0, 20), BackgroundTransparency = 1, TextColor3 = trang, Text = "",
	Font = Enum.Font.GothamMedium, TextSize = caiDat.coTS, TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
})
local p3 = UDim.new(0, 3)
tao("UIPadding", thongSo, {PaddingLeft = p3, PaddingRight = p3, PaddingTop = p3, PaddingBottom = p3})
local vienChu = tao("UIStroke", thongSo, {LineJoinMode = Enum.LineJoinMode.Round})
local chuyenMau = tao("UIGradient", thongSo, {Enabled = false})

local nhanAdmin = nhan(cuonSo, "👑 Admin: Ng Hữu Tiệp\n📞 Zalo: 0367251575", UDim2.new(1, -10, 0, 30), 11, CYAN)
nhanAdmin.TextStrokeTransparency = 0.4

local cuonGhi = boGoc(taoCuon(than, {BackgroundTransparency = 0, BackgroundColor3 = O_TOI}))
local ghiChu = tao("TextBox", cuonGhi, {
	Position = F(8, 6), Size = UDim2.new(1, -18, 0, 60), AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1, Text = caiDat.ghiChu, PlaceholderText = "✎ Ghi chú...",
	TextColor3 = trang, PlaceholderColor3 = Color3.fromRGB(200, 200, 200), Font = FD, TextSize = caiDat.co,
	MultiLine = true, TextWrapped = true, ClearTextOnFocus = false,
	TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
})
local mau7 = tao("UIGradient", ghiChu, {})
local tayKeo = taoTayKeo(than, 20)

-- ===== BẢNG GHI CHÚ TÁCH RIÊNG =====
local cuaSo = taoCuaSo({Position = F(caiDat.gx, caiDat.gy), Visible = false})
local tieuDeGhi = taoTieuDe(cuaSo, 12, 4, 52, "Ghi chú", 13)
local nutGop = nutX(cuaSo)
local tayKeoGhi = taoTayKeo(cuaSo, 20)

local anhNen = {}
local duongDanNen = anhTuFile("BangThongSo_nen.jpg", NEN_B64)
if duongDanNen then
	for _, cha in {khung, cuaSo} do
		table.insert(anhNen, boGoc(tao("ImageLabel", cha, {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = duongDanNen,
			ScaleType = Enum.ScaleType.Crop, ZIndex = -1,
		})))
	end
end

-- ===== CỬA SỔ CÀI ĐẶT =====
local cuaCaiDat = taoCuaSo({Visible = false, ZIndex = 20,
	BackgroundColor3 = Color3.fromRGB(20, 20, 28), BackgroundTransparency = 0.05})
local tieuDeCD = taoTieuDe(cuaCaiDat, 14, 6, 90, "⚙ Cài đặt", 15)
tao("UIGradient", tieuDe, {Color = mauGojo})
tao("UIGradient", tieuDeGhi, {Color = mauGojo})
local nutToCD = nutWin(cuaCaiDat, 66, XAM_RE)
oVuong(nutToCD, 0, 0, 10)
local nutDongCD = nutX(cuaCaiDat)
local tayKeoCD = taoTayKeo(cuaCaiDat, 28)
local bangCaiDat = taoCuon(cuaCaiDat, {Position = F(8, 40), Size = UDim2.new(1, -16, 1, -72), Active = true})
bangCaiDat.ScrollBarThickness = 6
tao("UIListLayout", bangCaiDat, {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder})
local p10, p6 = UDim.new(0, 10), UDim.new(0, 6)
tao("UIPadding", bangCaiDat, {PaddingLeft = p10, PaddingRight = p10, PaddingTop = p6, PaddingBottom = p6})

local function capNhatCD()
	local man = workspace.CurrentCamera.ViewportSize
	if caiDat.sto then
		local r = math.min(man.X - 20, 640)
		cuaCaiDat.Size = F(r, man.Y - 60)
		cuaCaiDat.Position = F((man.X - r) / 2, 8)
		return
	end
	caiDat.srong = math.clamp(caiDat.srong, 290, math.max(290, man.X - 20))
	caiDat.scao = math.clamp(caiDat.scao, 220, math.max(220, man.Y - 60))
	caiDat.sx = math.clamp(caiDat.sx, 0, math.max(0, man.X - caiDat.srong))
	caiDat.sy = math.clamp(caiDat.sy, 0, math.max(0, man.Y - caiDat.scao - 40))
	cuaCaiDat.Size = F(caiDat.srong, caiDat.scao)
	cuaCaiDat.Position = F(caiDat.sx, caiDat.sy)
end
capNhatCD()

local veLaiThongSo, capNhatNen, apDung
local thuTu = 0
local function dong(cao)
	thuTu += 1
	return tao("Frame", bangCaiDat, {Size = UDim2.new(1, 0, 0, cao), BackgroundTransparency = 1, LayoutOrder = thuTu})
end
local function tieuMuc(text)
	nhan(dong(22), text, UDim2.fromScale(1, 1), 11, Color3.fromRGB(150, 150, 170))
end
local function chinhSo(ten, layChuoi, doi)
	local d = dong(40)
	nhan(d, ten, UDim2.new(1, -140, 1, 0), 15, trang)
	local so = nhan(d, layChuoi(), F(68, 40), 13, trang)
	so.Position = UDim2.new(1, -102, 0, 0)
	so.TextXAlignment = Enum.TextXAlignment.Center
	for _, b in {{-1, -136, "−"}, {1, -34, "+"}} do
		local n = tron(taoNut(d, UDim2.new(1, b[2], 0.5, -17), F(34, 34), b[3]))
		n.Activated:Connect(function()
			doi(b[1])
			so.Text = layChuoi()
			luu()
		end)
	end
end
local function congTac(khoa, ten)
	local d = dong(38)
	nhan(d, ten, UDim2.new(1, -60, 1, 0), 15, trang)
	local nen = tron(tao("TextButton", d, {
		Position = UDim2.new(1, -50, 0.5, -13), Size = F(50, 26), Text = "", AutoButtonColor = false,
	}))
	local cham = tron(tao("Frame", nen, {Size = F(22, 22), BackgroundColor3 = trang}))
	local function ve()
		local bat = caiDat.hien[khoa] ~= false
		nen.BackgroundColor3 = bat and XANH or XAM
		cham.Position = F(bat and 26 or 2, 2)
	end
	ve()
	nen.Activated:Connect(function()
		caiDat.hien[khoa] = caiDat.hien[khoa] == false
		ve()
		veLaiThongSo()
		luu()
	end)
end

local function taoThe(cha)
	local the = boGoc(tao("Frame", cha, {Size = UDim2.new(1, -6, 0, 54), BackgroundColor3 = O_TOI, BackgroundTransparency = 0.25}))
	tron(tao("ImageLabel", the, {
		Position = F(4, 4), Size = F(46, 46), BackgroundColor3 = XAM,
		Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150",
	}))
	for i, chu in {player.DisplayName, "@" .. player.Name .. "  •  ID " .. player.UserId} do
		local l = nhan(the, chu, UDim2.new(1, -62, 0, 22), i == 1 and 15 or 11, trang)
		l.Position = F(58, i == 1 and 6 or 28)
		l.TextTruncate = Enum.TextTruncate.AtEnd
		l.TextStrokeTransparency = 0.3
		if i == 2 then
			l.TextScaled = true
			tao("UITextSizeConstraint", l, {MaxTextSize = 11, MinTextSize = 7})
		end
	end
	return the
end
local theChinh = taoThe(cuonSo)

local hangTab = dong(36)
local tab1 = taoNut(hangTab, UDim2.fromScale(0, 0), UDim2.new(0.5, -3, 1, -2), "🎨 Giao diện")
local tab2 = taoNut(hangTab, UDim2.new(0.5, 3, 0, 0), UDim2.new(0.5, -3, 1, -2), "👤 Tài khoản")

-- PHẦN 1: GIAO DIỆN
tieuMuc("CỠ CHỮ")
chinhSo("Chữ thông tin", function() return tostring(caiDat.coTS) end, function(b)
	caiDat.coTS = math.clamp(caiDat.coTS + b, 10, 28)
	thongSo.TextSize = caiDat.coTS
end)
chinhSo("Chữ ghi chú", function() return tostring(caiDat.co) end, function(b)
	caiDat.co = math.clamp(caiDat.co + b * 2, 12, 40)
	ghiChu.TextSize = caiDat.co
end)

tieuMuc("GIAO DIỆN")
local BANG_MAU = {
	{"Trắng", trang}, {"Xanh Gojo", CYAN}, {"Tím", Color3.fromRGB(170, 110, 255)}, {"Đỏ", Color3.fromRGB(255, 80, 90)},
	{"Vàng", Color3.fromRGB(255, 215, 70)}, {"Lục", Color3.fromRGB(80, 255, 140)}, {"Hồng", Color3.fromRGB(255, 120, 200)},
	{"Đen", Color3.new(0, 0, 0)}, {"7 màu"}, {"Gojo"},
}
local function mucMau(i) return BANG_MAU[math.clamp(math.floor(i), 1, #BANG_MAU)] end
local function chonMau(khoa, ten)
	chinhSo(ten, function() return mucMau(caiDat[khoa])[1] end, function(b)
		local viTri = math.clamp(math.floor(caiDat[khoa]), 1, #BANG_MAU)
		caiDat[khoa] = (viTri - 1 + b) % #BANG_MAU + 1
		apDung()
	end)
end
chonMau("mauChu", "Màu chữ")
chonMau("mauVienChu", "Màu viền chữ")
chinhSo("Độ dày viền", function() return caiDat.dayVien == 0 and "Tắt" or tostring(caiDat.dayVien) end, function(b)
	caiDat.dayVien = math.clamp(caiDat.dayVien + b * 0.5, 0, 3)
	apDung()
end)
chonMau("mauKhung", "Màu khung")
chinhSo("Trong suốt", function() return math.floor(caiDat.mo * 100 + 0.5) .. "%" end, function(b)
	caiDat.mo = math.clamp(caiDat.mo + b * 0.25, 0, 1)
	capNhatNen()
end)
chinhSo("Hiệu ứng", function() return caiDat.hieuUng and "Bật" or "Tắt" end, function()
	caiDat.hieuUng = not caiDat.hieuUng
end)
chinhSo("Nền video", function() return caiDat.video and "Bật" or "Tắt" end, function()
	caiDat.video = not caiDat.video
	apDung()
end)
local ranh = thuTu

-- PHẦN 2: TÀI KHOẢN VÀ SERVER
tieuMuc("NGƯỜI CHƠI")
thuTu += 1
taoThe(bangCaiDat).LayoutOrder = thuTu
tieuMuc("THÔNG SỐ TÀI KHOẢN / SERVER")
thuTu += 1
local chiTiet = nhan(bangCaiDat, "", UDim2.new(1, 0, 0, 0), 13, trang)
chiTiet.AutomaticSize = Enum.AutomaticSize.Y
chiTiet.TextWrapped = true
chiTiet.LayoutOrder = thuTu

local nutChep = taoNut(dong(34), UDim2.new(), UDim2.fromScale(1, 1), "📋 Sao chép mã server")
nutChep.Activated:Connect(function()
	local chep = setclipboard or toclipboard
	local ok = chep and pcall(chep, game.JobId)
	nutChep.Text = ok and "✔ Đã sao chép" or "Executor không hỗ trợ"
	task.delay(1.5, function() nutChep.Text = "📋 Sao chép mã server" end)
end)
for _, nenBat in {true, false} do
	tieuMuc(nenBat and "✅ NÊN BẬT" or "⚪ KHUYÊN TẮT")
	for _, m in DANH_SACH do
		if (m[3] == true) == nenBat then congTac(m[1], m[2]) end
	end
end

local function chonTab(so)
	for _, o in bangCaiDat:GetChildren() do
		if o:IsA("GuiObject") and o.LayoutOrder > 1 then
			o.Visible = (o.LayoutOrder <= ranh) == (so == 1)
		end
	end
	tab1.BackgroundColor3 = so == 1 and XANH or XAM
	tab2.BackgroundColor3 = so == 2 and XANH or XAM
	bangCaiDat.CanvasPosition = Vector2.zero
end
tab1.Activated:Connect(function() chonTab(1) end)
tab2.Activated:Connect(function() chonTab(2) end)
chonTab(1)

nutCaiDat.Activated:Connect(function()
	capNhatCD()
	cuaCaiDat.Visible = not cuaCaiDat.Visible
end)
nutDongCD.Activated:Connect(function() cuaCaiDat.Visible = false end)
nutToCD.Activated:Connect(function()
	caiDat.sto = not caiDat.sto
	capNhatCD()
	luu()
end)

-- ===== NỀN TRONG SUỐT =====
ghiChu.TextStrokeTransparency = 0.4
tieuDe.TextStrokeTransparency = 0.4
tieuDeGhi.TextStrokeTransparency = 0.4
capNhatNen = function()
	khung.BackgroundTransparency = caiDat.mo
	cuaSo.BackgroundTransparency = caiDat.mo
	cuonGhi.BackgroundTransparency = caiDat.mo
	for _, a in anhNen do a.ImageTransparency = math.clamp(caiDat.mo, 0.35, 1) end
	for _, n in {tayKeo, tayKeoGhi} do n.BackgroundTransparency = math.max(caiDat.mo, 0.4) end
end
capNhatNen()

-- ===== KÍCH CỠ VÀ VỊ TRÍ =====
local function capNhatKichCo()
	local man = workspace.CurrentCamera.ViewportSize
	caiDat.rong = math.clamp(caiDat.rong, 240, math.max(240, man.X - 20))
	caiDat.cao = math.clamp(caiDat.cao, 240, math.max(240, man.Y - 60))
	than.Visible = not caiDat.thuNho
	hinhThu.Visible = not caiDat.thuNho
	hinhMo.Visible = caiDat.thuNho

	local caoChu = TextService:GetTextSize(thongSo.Text, thongSo.TextSize, thongSo.Font,
		Vector2.new(math.max(50, caiDat.rong - 28), 10000)).Y + 10
	local yAdmin = theChinh.Visible and 60 or 0
	nhanAdmin.Position = F(3, yAdmin)
	thongSo.Position = F(0, yAdmin + 32)
	thongSo.Size = UDim2.new(1, -6, 0, caoChu)
	local noiDung = yAdmin + 32 + caoChu
	local caoSo, cao
	if caiDat.tach then
		caoSo = math.clamp(noiDung, 20, math.max(20, man.Y - 130))
		cao = 40 + caoSo + 24
	else
		caoSo = math.clamp(noiDung, 20, math.max(20, man.Y - 220))
		cao = math.clamp(caiDat.cao, 40 + caoSo + 120, math.max(40 + caoSo + 120, man.Y - 60))
	end
	khung.Size = F(caiDat.rong, caiDat.thuNho and 40 or cao)
	local x = math.clamp(man.X * caiDat.xs + caiDat.x, 0, math.max(0, man.X - caiDat.rong))
	local y = math.clamp(man.Y * caiDat.ys + caiDat.y, 0, math.max(0, man.Y - 100))
	caiDat.x, caiDat.y = x - man.X * caiDat.xs, y - man.Y * caiDat.ys
	khung.Position = UDim2.new(caiDat.xs, caiDat.x, caiDat.ys, caiDat.y)
	cuonSo.Size = UDim2.new(1, -16, 0, caoSo)

	cuonGhi.Parent = caiDat.tach and cuaSo or than
	cuonGhi.Position = F(10, caiDat.tach and 34 or caoSo + 8)
	cuonGhi.Size = caiDat.tach and UDim2.new(1, -20, 1, -60) or UDim2.new(1, -20, 0, cao - 40 - caoSo - 30)

	caiDat.grong = math.clamp(caiDat.grong, 180, math.max(180, man.X - 20))
	caiDat.gcao = math.clamp(caiDat.gcao, 140, math.max(140, man.Y - 60))
	cuaSo.Size = F(caiDat.grong, caiDat.gcao)
	caiDat.gx = math.clamp(caiDat.gx, 0, math.max(0, man.X - caiDat.grong))
	caiDat.gy = math.clamp(caiDat.gy, 0, math.max(0, man.Y - caiDat.gcao - 40))
	cuaSo.Position = F(caiDat.gx, caiDat.gy)
	cuaSo.Visible = caiDat.tach
end

local function capNhatDong()
	khung.Visible = not caiDat.an
	nutMoLai.Visible = caiDat.an
end
capNhatDong()
for _, n in {nutDong, nutMoLai} do
	n.Activated:Connect(function()
		caiDat.an = not caiDat.an
		capNhatDong()
		luu()
	end)
end
thongSo:GetPropertyChangedSignal("TextSize"):Connect(capNhatKichCo)
local function doiTach()
	caiDat.tach = not caiDat.tach
	capNhatKichCo()
	luu()
end
nutTach.Activated:Connect(doiTach)
nutGop.Activated:Connect(doiTach)
nutAn.Activated:Connect(function()
	caiDat.thuNho = not caiDat.thuNho
	capNhatKichCo()
	luu()
end)
ghiChu:GetPropertyChangedSignal("Text"):Connect(function()
	caiDat.ghiChu = ghiChu.Text
	canLuu = true
end)
ghiChu.FocusLost:Connect(luu)

-- ===== KÉO DI CHUYỂN & KÉO TO NHỎ =====
local keo
local ketNoi = {}
for nut, kieu in {[tieuDe] = "diChuyen", [tayKeo] = "kichCo", [tieuDeGhi] = "diChuyenGhi",
	[tayKeoGhi] = "kichCoGhi", [tieuDeCD] = "diChuyenCD", [tayKeoCD] = "kichCoCD"} do
	nut.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			keo = {input = i, kieu = kieu, diemDau = i.Position, viTri = khung.Position, rong = caiDat.rong, cao = caiDat.cao,
				viTriGhi = cuaSo.Position, sx = caiDat.sx, sy = caiDat.sy, srong = caiDat.srong, scao = caiDat.scao,
				grong = caiDat.grong, gcao = caiDat.gcao}
		end
	end)
end
table.insert(ketNoi, UIS.InputChanged:Connect(function(i)
	if not keo then return end
	if i ~= keo.input and i.UserInputType ~= Enum.UserInputType.MouseMovement then return end
	local d = i.Position - keo.diemDau
	if keo.kieu == "diChuyenCD" or keo.kieu == "kichCoCD" then
		if caiDat.sto then return end
		if keo.kieu == "diChuyenCD" then
			caiDat.sx, caiDat.sy = keo.sx + d.X, keo.sy + d.Y
		else
			caiDat.srong, caiDat.scao = keo.srong + d.X, keo.scao + d.Y
		end
		capNhatCD()
	elseif keo.kieu == "diChuyen" then
		khung.Position = keo.viTri + F(d.X, d.Y)
		local p = khung.Position
		caiDat.xs, caiDat.x, caiDat.ys, caiDat.y = p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset
	elseif keo.kieu == "diChuyenGhi" then
		cuaSo.Position = keo.viTriGhi + F(d.X, d.Y)
		caiDat.gx, caiDat.gy = cuaSo.Position.X.Offset, cuaSo.Position.Y.Offset
	elseif keo.kieu == "kichCoGhi" then
		caiDat.grong, caiDat.gcao = keo.grong + d.X, keo.gcao + d.Y
		capNhatKichCo()
	else
		caiDat.rong = keo.rong + d.X
		if not caiDat.tach then caiDat.cao = keo.cao + d.Y end
		capNhatKichCo()
	end
end))
table.insert(ketNoi, UIS.InputEnded:Connect(function(i)
	if keo and (i == keo.input or i.UserInputType == Enum.UserInputType.MouseButton1) then
		keo = nil
		capNhatKichCo()
		luu()
	end
end))
table.insert(ketNoi, player.OnTeleport:Connect(luu))
table.insert(ketNoi, workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
	capNhatKichCo()
	capNhatCD()
end))

-- ===== CẬP NHẬT THÔNG SỐ =====
local khungHinh, moc, fps = 0, os.clock(), 0
veLaiThongSo = function()
	local ds = {}
	local function them(khoa, chuoi)
		if caiDat.hien[khoa] ~= false then table.insert(ds, chuoi) end
	end
	local function nhom(tenNhom, ve)
		local viTri = #ds + 1
		ve()
		if #ds >= viTri then table.insert(ds, viTri, tenNhom) end
	end
	local t = os.time() - batDau
	local nv = player.Character
	local hum = nv and nv:FindFirstChildOfClass("Humanoid")
	local goc = nv and nv:FindFirstChild("HumanoidRootPart")
	local loai = player.MembershipType == Enum.MembershipType.Premium and "Premium" or "Thường"
	local ping = math.floor(player:GetNetworkPing() * 1000)
	local soNguoi = #Players:GetPlayers() .. "/" .. Players.MaxPlayers

	nhom("── TÀI KHOẢN ──", function()
		them("ten", "👤 " .. player.DisplayName .. " (@" .. player.Name .. ")")
		them("daChoi", string.format("⏱ Thời gian chơi: %02d:%02d:%02d", t // 3600, t // 60 % 60, t % 60))
		them("id", "🆔 " .. player.UserId)
		them("tuoi", "📅 Tuổi acc: " .. player.AccountAge .. " ngày")
		them("premium", "⭐ Loại: " .. loai)
		them("team", "🚩 Đội: " .. (player.Team and player.Team.Name or "Không có"))
		them("mau", "❤ Máu: " .. (hum and (math.floor(hum.Health) .. "/" .. math.floor(hum.MaxHealth)) or "—"))
		them("tocdo", "🏃 Tốc độ: " .. (hum and math.floor(hum.WalkSpeed) or "—") .. " | Nhảy: "
			.. (hum and math.floor(hum.UseJumpPower and hum.JumpPower or hum.JumpHeight) or "—"))
		them("vitri", "📍 Vị trí: " .. (goc and string.format("%.0f, %.0f, %.0f", goc.Position.X, goc.Position.Y, goc.Position.Z) or "—"))
		local ls = player:FindFirstChild("leaderstats")
		if ls then
			for _, v in ls:GetChildren() do
				if v:IsA("ValueBase") then them("leader", "🏆 " .. v.Name .. ": " .. tostring(v.Value)) end
			end
		end
	end)
	nhom("── SERVER ──", function()
		them("fps", "⚡ FPS: " .. fps)
		them("ping", "📶 Ping: " .. ping .. " ms")
		them("ram", "💾 Bộ nhớ: " .. math.floor(Stats:GetTotalMemoryUsageMb()) .. " MB")
		them("nguoi", "👥 Người chơi: " .. soNguoi)
		them("map", "🗺 Place ID: " .. game.PlaceId)
		them("job", "🖥 Server: " .. string.sub(game.JobId, 1, 8))
		them("gio", "🕒 Giờ: " .. os.date("%H:%M:%S"))
		them("trangThai", coFile and "💽 Tự lưu: bật" or "💽 Tự lưu: executor không hỗ trợ")
		them("trangThai", trangThaiHop)
	end)
	thongSo.Text = table.concat(ds, "\n")
	chiTiet.Text = table.concat({
		"Tuổi acc: " .. player.AccountAge .. " ngày  •  " .. loai,
		"Người chơi: " .. soNguoi,
		"Ping: " .. ping .. " ms  •  FPS: " .. fps,
		"Place ID: " .. game.PlaceId,
		"Mã server: " .. game.JobId,
	}, "\n")
	theChinh.Visible = caiDat.hien.the ~= false
	capNhatKichCo()
end
veLaiThongSo()

-- ===== HIỆU ỨNG =====
local function chay(o, giay, dich, kieu)
	Tween:Create(o, TweenInfo.new(giay, kieu or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), dich):Play()
end
for _, goc in {khung, cuaSo, cuaCaiDat} do
	local ty = tao("UIScale", goc, {})
	local function bat()
		if not (goc.Visible and caiDat.hieuUng) then return end
		ty.Scale = 0.6
		chay(ty, 0.45, {Scale = 1}, Enum.EasingStyle.Back)
	end
	goc:GetPropertyChangedSignal("Visible"):Connect(bat)
	bat()
	for _, n in goc:GetDescendants() do
		if n:IsA("TextButton") then
			local s = tao("UIScale", n, {})
			local function tha() chay(s, 0.2, {Scale = 1}, Enum.EasingStyle.Back) end
			n.MouseButton1Down:Connect(function()
				if caiDat.hieuUng then chay(s, 0.08, {Scale = 0.8}) end
			end)
			n.MouseButton1Up:Connect(tha)
			n.MouseLeave:Connect(tha)
		end
	end
end

local hat = {}
for _, cha in {khung, cuaSo} do
	local lop = tao("Frame", cha, {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 0})
	for n = 1, 12 do
		local co = math.random(2, 6)
		local h = tron(tao("Frame", lop, {Size = F(co, co), BorderSizePixel = 0, BackgroundColor3 = n % 2 == 0 and CYAN or TIM}))
		table.insert(hat, {o = h, lop = lop, x = math.random(), y = math.random(), v = math.random(5, 16) / 100, pha = math.random() * 6})
	end
end
local tyNut = tao("UIScale", nutMoLai, {})
local vienNut = tao("UIStroke", nutMoLai, {Thickness = 2, Color = trang, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
local mauNut = tao("UIGradient", vienNut, {Color = mauGojo})

-- ===== NỀN VIDEO (nếu có file) =====
local TEN_VIDEO = "BangThongSo_nen.webm"
local lopVideo = {}
if layAnh and isfile and isfile(TEN_VIDEO) then
	local ok, duongDan = pcall(layAnh, TEN_VIDEO)
	if ok then
		for _, cha in {khung, cuaSo} do
			local lop = tao("Frame", cha, {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = -1})
			local v = tao("VideoFrame", lop, {Video = duongDan, Looped = true, Volume = 0, BorderSizePixel = 0, BackgroundTransparency = 1})
			tao("Frame", lop, {Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, ZIndex = 2,
				BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.5})
			local function canChinh()
				local r, c = cha.Size.X.Offset, cha.Size.Y.Offset
				local w = math.max(r, c * 16 / 9)
				v.Size = F(w, w * 9 / 16)
				v.Position = F(math.clamp(r / 2 - w * 0.4, r - w, 0), 0)
			end
			cha:GetPropertyChangedSignal("Size"):Connect(canChinh)
			canChinh()
			table.insert(lopVideo, {lop = lop, v = v, cha = cha})
		end
	end
end

-- ===== MÀU =====
local function cauVong(goc)
	local diem = {}
	for n = 0, 6 do
		table.insert(diem, ColorSequenceKeypoint.new(n / 6, Color3.fromHSV((goc + n / 7) % 1, 0.75, 1)))
	end
	return ColorSequence.new(diem)
end
local function mauDon(chiSo, t)
	local muc = mucMau(chiSo)
	if muc[2] then return muc[2] end
	if muc[1] == "7 màu" then return Color3.fromHSV((t * 0.2) % 1, 0.75, 1) end
	return CYAN:Lerp(TIM, (math.sin(t * 2) + 1) / 2)
end
apDung = function()
	local t = os.clock()
	local chu = mucMau(caiDat.mauChu)
	chuyenMau.Enabled = not chu[2]
	chuyenMau.Color = chu[1] == "Gojo" and mauGojo or cauVong((t * 0.3) % 1)
	thongSo.TextColor3 = chu[2] or trang
	thongSo.TextStrokeTransparency = 1
	vienChu.Color = mauDon(caiDat.mauVienChu, t)
	vienChu.Thickness = caiDat.dayVien
	vienChu.Enabled = caiDat.dayVien > 0

	local vm = mucMau(caiDat.mauKhung)
	local day = vm[2] and ColorSequence.new(vm[2]) or (vm[1] == "Gojo" and mauGojo or cauVong((t * 0.3) % 1))
	for _, g in xoay do g.Color = day end

	mau7.Enabled = caiDat.hieuUng
	if caiDat.hieuUng then mau7.Color = cauVong((t * 0.3) % 1) end
	for _, l in lopVideo do
		l.lop.Visible = caiDat.video
		l.v.Playing = caiDat.video and l.cha.Visible
	end
	for _, a in anhNen do a.Visible = not (caiDat.video and #lopVideo > 0) end
end
apDung()

local lanMau = 0
table.insert(ketNoi, RunService.RenderStepped:Connect(function(dt)
	local t = os.clock()
	for _, h in hat do h.lop.Visible = caiDat.hieuUng end
	if caiDat.hieuUng then
		for _, g in xoay do g.Rotation = (t * 60) % 360 end
		for _, h in hat do
			h.y -= h.v * dt
			if h.y < -0.05 then h.y, h.x = 1.05, math.random() end
			h.o.Position = UDim2.fromScale(h.x + math.sin(t + h.pha) * 0.03, h.y)
			h.o.BackgroundTransparency = 0.35 + math.sin(t * 3 + h.pha) * 0.3
		end
		tyNut.Scale = 1 + math.sin(t * 3) * 0.06
		vienNut.Transparency = 0.25 + math.sin(t * 3) * 0.25
		mauNut.Rotation = (t * 120) % 360
	else
		tyNut.Scale, vienNut.Transparency = 1, 0
	end
	if t - lanMau >= 0.05 then
		lanMau = t
		apDung()
	end
	khungHinh += 1
	local qua = t - moc
	if qua >= 1 then
		fps = math.floor(khungHinh / qua + 0.5)
		khungHinh, moc = 0, t
		if canLuu then luu() end
		veLaiThongSo()
	end
end))

env.TatBangThongSo = function()
	luu()
	for _, c in ketNoi do c:Disconnect() end
	gui:Destroy()
end
