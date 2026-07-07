

type ClientNetwork={
    [string]:RBXScriptConnection
}

--
local ReplicatedStorage=game:GetService("ReplicatedStorage")

--
local Follow=ReplicatedStorage.Remotes.Follow::RemoteEvent

local ClientNetwork={}::ClientNetwork


ClientNetwork.Follow=Follow.OnClientEvent:Connect(
    function(player:Player,root:BasePart,pos:CFrame)
      
        if not player or not root or not pos then return end 
        root.CFrame=pos



        


end)












return ClientNetwork