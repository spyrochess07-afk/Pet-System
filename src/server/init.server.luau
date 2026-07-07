local Pet=require(script.Pet)
local _Network=require(script.Network)





game:GetService("Players").PlayerAdded:Connect(function(player: Player)
   if player then
    print("Player has joined")
    task.wait(1.5)
   local _thanasis= Pet.new("Elephant")
   end
    
end)


local TweenService=game:GetService("TweenService")

local part=Instance.new("Part")
part.Size=Vector3.new(4,4,4)
part.Parent=workspace

local tweenInfo=TweenInfo.new(2,Enum.EasingStyle.Linear,Enum.EasingDirection.In)

local properties={CFrame=CFrame.new(3,6,7)}


