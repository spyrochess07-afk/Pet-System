
-- Services and dependancies
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Drop = ReplicatedStorage.Remotes.Drop :: RemoteEvent
local Pet=require(script.Parent.Pet)

type Network={
    [string]:RBXScriptConnection

}





local Network = {} ::Network
 


Network.Drop=Drop.OnServerEvent:Connect(function(player: Player)
    print("Accepted")
    if not player then return end 
    local pet:Pet.PetObject=Pet.OwnedPets[player]
    
    if not pet then 
        print("this pet is not owned by a player haha")
        return 
    end
    

    pet:Drop()

end)






return Network