
local UIS=game:GetService("UserInputService")
local _ClientNetwork=require(script.ClientNetwork)

local RepS=game:GetService("ReplicatedStorage")
local Drop=RepS.Remotes.Drop::RemoteEvent


UIS.InputBegan:Connect(function(input: InputObject, prc: boolean)
    if not input or prc then return end 

    if input.KeyCode==Enum.KeyCode.Q then 
        print("sas")
        Drop:FireServer()
        print("y")
    end 


end)