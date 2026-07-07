local Profile=require(script.Parent.Profile)



local DataManager={}


DataManager.GetProfile=function(player:Player)
   
    local profile=Profile[player]
   
    repeat 
        task.wait()
    until profile

    return profile
    
end















return DataManager
