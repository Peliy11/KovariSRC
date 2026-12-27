local Config = {
	Name = "Kovari",
	Folder = "Kovari",

	FreeUrl = "https://raw.githubusercontent.com/Peliy11/KovariSRC/refs/heads/main/gamesOBF/",

	PremiumUrl = nil,

	DiscordInvite = "fcQJNYMyFP",

	Retries = 3,
	RetryDelay = 3,
}

-- [game.GameId (universe ID, not place ID)] = script file name in FreeUrl
local Games = {
	[111958650] = "Obf_arsenal.luau", -- Arsenal
	-- Remove the "--" at the start of a line once that file has code in it
	-- [245662005] = "Obf_Jb.luau", -- Jailbreak
	-- [3317771874] = "Obf_ps99.luau", -- Pet Simulator 99
	-- [6035872082] = "Obf_Rivals.luau", -- Rivals
}

local KeyErrors = {
	invalid_key = "doesn't exist",
	key_expired = "has expired",
	key_blacklisted = "is blocked",
	invalid_fingerprint = "is linked to another PC",
}

if not game:IsLoaded() then
	game.Loaded:Wait()
end

local HttpService = game:GetService("HttpService")
local StarterGui = game:GetService("StarterGui")
local Player = game:GetService("Players").LocalPlayer

local HttpRequest = (http and http.request) or request or http_request
local KeyFile = Config.Folder .. "/key.txt"
local DiscordFile = Config.Folder .. "/discord.txt"

-- Helpers

local function Notify(Text, Options)
	local Data = { Title = Config.Name, Text = Text, Duration = 15 }

	for Name, Value in pairs(Options or {}) do
		Data[Name] = Value
	end

	pcall(StarterGui.SetCore, StarterGui, "SendNotification", Data)
end

local function ReadFile(Path)
	local Success, Content = pcall(readfile, Path)
	return Success and Content or nil
end

local function SaveFile(Path, Content)
	pcall(function()
		if not isfolder(Config.Folder) then
			makefolder(Config.Folder)
		end

		writefile(Path, Content)
	end)
end

local function PostJson(Url, Body, Headers)
	local AllHeaders = { ["Content-Type"] = "application/json" }

	for Name, Value in pairs(Headers or {}) do
		AllHeaders[Name] = Value
	end

	local Success, Response = pcall(function()
		return HttpRequest({
			Url = Url,
			Method = "POST",
			Headers = AllHeaders,
			Body = HttpService:JSONEncode(Body),
		})
	end)

	return Success and Response or nil
end

-- Calls Fetch until it returns a result or a final error
local function Retry(Fetch)
	for Try = 1, Config.Retries do
		local Result, Error = Fetch()

		if Result or Error then
			return Result, Error
		end

		if Try < Config.Retries then
			task.wait(Config.RetryDelay)
		end
	end

	return nil
end

-- Discord

local function OpenDiscord()
	local Response = PostJson("http://127.0.0.1:6463/rpc?v=1", {
		cmd = "INVITE_BROWSER",
		args = { code = Config.DiscordInvite },
		nonce = HttpService:GenerateGUID(false),
	}, { Origin = "https://discord.com" })

	if not Response or Response.StatusCode ~= 200 then
		pcall(setclipboard, "https://discord.gg/" .. Config.DiscordInvite)
		Notify("Discord invite copied to your clipboard.")
	end
end

-- Opens the invite on the first run only
local function JoinDiscord()
	if not Config.DiscordInvite or ReadFile(DiscordFile) then
		return
	end

	SaveFile(DiscordFile, "Opened")
	OpenDiscord()
end

-- Scripts

local function GetKey()
	local Key = getgenv().script_key

	if type(Key) ~= "string" or Key == "" then
		Key = ReadFile(KeyFile)
	end

	return Key ~= "" and Key or nil
end

local function FetchFree()
	local Success, Source = pcall(game.HttpGet, game, Config.FreeUrl .. Games[game.GameId])
	return Success and Source or nil
end

-- The server replies with either:
--   200 and the script's source
--   any other code and { "status": "invalid_key" } (or another name from KeyErrors)
local function FetchPremium(Key)
	local Response = PostJson(Config.PremiumUrl, { key = Key, game = game.GameId })

	if not Response then
		return nil
	end

	if Response.StatusCode == 200 then
		return Response.Body
	end

	local Success, Status = pcall(function()
		return HttpService:JSONDecode(Response.Body).status
	end)

	return nil, Success and Status and KeyErrors[Status] or nil
end

local function GetSource()
	local Key = Config.PremiumUrl and GetKey()

	if Key then
		local Source, Error = Retry(function()
			return FetchPremium(Key)
		end)

		if Source then
			getgenv().script_key = Key
			SaveFile(KeyFile, Key)
			return Source
		end

		Notify("Your key " .. (Error or "couldn't be checked") .. ". Starting the free version.")
	end

	getgenv().script_key = nil
	return Retry(FetchFree)
end

-- Start

if not Games[game.GameId] then
	return Player:Kick(Config.Name .. " doesn't support this game.")
end

task.spawn(JoinDiscord)

local Source = GetSource()
local Script, CompileError

if Source then
	Script, CompileError = loadstring(Source)
end

if not Script then
	warn(Config.Name .. " failed to load: " .. tostring(CompileError or "download failed"))
	return Player:Kick(Config.Name .. " couldn't load. Try again in a minute.")
end

Script()