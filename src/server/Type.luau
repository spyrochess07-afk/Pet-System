





function reverse<T>(tbl:{T}):{T}
    local result:{T}={}
    for i=#tbl,1,-1 do 
        table.insert(result,tbl[i])
    end 
    return result
end 


local _x:{number}=reverse({2,4,5})
local _y:{{string}}=reverse({{"string"},{"Jeff"}})

