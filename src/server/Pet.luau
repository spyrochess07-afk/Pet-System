local PetConfig = require(game.ReplicatedStorage.Shared.PetConfig)
local Janitor = require(game:GetService("ReplicatedStorage").Packages.Janitor)
type Janitor = typeof(Janitor.new())

--
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
--

local Follow = ReplicatedStorage.Remotes.Follow :: RemoteEvent

local Pet = {} :: PetClass
Pet.__index = Pet

export type PetData = {
	Name: string?,
	Model: Model?,
	Prompt: ProximityPrompt?,
	Root: BasePart?,
	__janitor: Janitor,
	IsHeld: boolean?,
	Weld: WeldConstraint?,
	Owner: Player?,
	Id: string?,
}

type PetClass = {
	__index: PetClass,
	new: (name: string) -> PetObject,
	CreateInstance: (self: PetObject) -> (),
	CreatePrompt: (self: PetObject) -> (),
	OnPickupHold: (self: PetObject) -> (),
	Destroy: (self: PetObject) -> (),
	Drop: (self: PetObject) -> (),
	Serialize: (self: PetObject) -> {},
	OwnedPets: { [Player]: PetObject },
	OwnedPetsReverse: { [PetObject]: Player },
	GenerateMoney: (self: PetObject) -> (),
	OnPickupFollow: (self: PetObject) -> (),
}

export type PetObject = PetData & typeof(Pet)

Pet.OwnedPets = {}
Pet.OwnedPetsReverse = {}

function Pet.new(name: string): PetObject
	local self = setmetatable({} :: any, Pet) :: PetObject

	self.__janitor = Janitor.new()
	self.Id = HttpService:GenerateGUID(false)
	self.Name = name
	self.Model = nil
	self.Prompt = nil
	self.Root = nil
	self.IsHeld = false
	self.Owner = nil
	self:CreateInstance()

	return self
end

function Pet:CreateInstance()
	print("Spawning instance " .. self.Name :: string)

	local data = PetConfig[self.Name]

	if not data then
		print("No model found in the configuration")
	end

	local model: Model = data.Model:Clone()
	local root = model:FindFirstChild("Root") :: BasePart

	if not root then
		print("No root found for this model")
	end

	model:PivotTo(CFrame.new(3, 3, 3))
	model.Parent = workspace

	self.Root = root
	self.Model = model

	self.__janitor:Add(model, "Destroy")

	print("Model instantiated")

	self:CreatePrompt()
end

function Pet:CreatePrompt()
	local prompt: ProximityPrompt = Instance.new("ProximityPrompt")
	prompt.MaxActivationDistance = 15
	prompt.ActionText = "Pick up"
	prompt.ObjectText = self.Name :: string
	prompt.HoldDuration = 2
	prompt.Enabled = true
	prompt.Parent = self.Root

	self.Prompt = prompt
	self.__janitor:Add(prompt, "Destroy")

	self:OnPickupFollow()
end

function Pet:OnPickupHold()
	if self.Prompt == nil then
		return
	end

	self.__janitor:Add(
		self.Prompt.Triggered:Connect(function(player: Player)
			if not player then
				return
			end

			local character = player.Character
			if not character then
				return
			end

			local rightHand = character:FindFirstChild("RightHand") :: BasePart
			if not rightHand then
				return
			end
			rightHand.Anchored = false

			local model = self.Model :: Model

			for _, child in pairs(model:GetChildren()) do
				if child:IsA("BasePart") then
					child.Massless = true
					child.CanCollide = false
					if child.Name == "Root" then
						child.Anchored = false
					end
				end
			end

			local weld = Instance.new("WeldConstraint")
			weld.Part0 = self.Root :: BasePart
			weld.Part1 = rightHand
			weld.Parent = self.Root

			self.Owner = player

			Pet.OwnedPets[player] = self
			Pet.OwnedPetsReverse[self] = player

			self.Prompt.Enabled = false
			self.Weld = weld
			self.IsHeld = true

			self.__janitor:Add(weld, "Destroy", "Weld")

			print("Prompt has been triggered!")
		end),
		"Disconnect"
	)
end

function Pet:OnPickupFollow()
	if self.Prompt == nil then
		return
	end
	if not self.Root then
		return
	end
	self.__janitor:Add(self.Prompt.Triggered:Connect(function(player: Player)
		if not player then
			return
		end
		local character = player.Character
		if not character then
			return
		end
		local hrp = character:FindFirstChild("HumanoidRootPart") :: BasePart
		if not hrp then
			return
		end
		local offset = CFrame.new(0, 0, 15):Inverse()
		
		self.__janitor:Add(RunService.Heartbeat:Connect(function(dt)
			
			local playerPos = hrp.CFrame
			local futurePos = playerPos * offset

			self.Root.CFrame=futurePos
			
			Follow:FireClient(player,self.Root, futurePos )
			
		end))
	end))
end

function Pet:Drop()
	if not self then
		return
	end

	if not self.IsHeld then
		return
	end
	if not self.Weld then
		return
	end

	local model = self.Model :: Model

	for _, child in pairs(model:GetChildren()) do
		if child:IsA("BasePart") then
			child.Massless = false
			child.CanCollide = true
			child.Anchored = false
		end
	end

	self.__janitor:Remove("Weld")
	print("Weld destroyed")

	local player = Pet.OwnedPetsReverse[self]

	if player then
		Pet.OwnedPets[player] = nil
		Pet.OwnedPetsReverse[self] = nil
	end

	self.IsHeld = false
	self.Weld = nil

	if self.Prompt then
		self.Prompt.Enabled = true
	end
end

function Pet:Destroy()
	self.__janitor:Destroy()
	self.Name = nil
	self.Model = nil
	self.Root = nil
	self.Prompt = nil
	self.IsHeld = nil
	self.Id = nil
end

return Pet





