function connect()
    DBConnection = dbConnect( "mysql", "dbname=v2shop;host=127.0.0.1;charset=utf8", "root", "" )
    if (not DBConnection) then
        outputDebugString("Hiba: Nem sikerült kapcsolódni a MySQL szerverhez")
    else
        outputDebugString("Siker: Kapcsolódva a MySQL szerverhez!")
        local query = dbQuery(DBConnection, "SELECT * FROM shops")
        local result, num_rows = dbPoll(query, 500)
        if result then
            for _, row in ipairs(result) do
                local shopPed = createPed(tonumber(row.skin), tonumber(row.posX), tonumber(row.posY), tonumber(row.posZ), tonumber(row.rotZ))
                if isElement(shopPed) then
                    setElementInterior(shopPed, tonumber(row.interior))
                    setElementDimension(shopPed, tonumber(row.dimension))
                    setElementFrozen(shopPed, true) -- Érdemes lefagyasztani a boltost
                    setElementData(shopPed, "shopID", row.id)
                    setElementData(shopPed, "shopName", row.name) -- Esetleg a nevét is tárolhatod rajta
                end
            end
        else
            outputDebugString("Hiba: Nem sikerült lekérni a boltokat az adatbázisból!")
        end
    end
end
addEventHandler("onResourceStart",resourceRoot, connect)

addCommandHandler("createshop", function(player, cmd, ...)
    -- Az összes beírt paramétert egy táblába rakjuk
    local args = {...}
    
    -- Megszámoljuk a paramétereket
    -- Kell legalább egy név (1. elem) és egy skin ID (utolsó elem)
    if #args < 2 then
        outputChatBox("Használat: /createshop [név több szóval is lehet] [skin]", player, 255, 0, 0)
        return
    end

    -- Kivesszük az utolsó elemet, ami a skin ID lesz
    local skin = tonumber(args[#args])
    
    -- Ha az utolsó elem nem szám, akkor baj van
    if not skin then
        outputChatBox("Hiba: Az utolsó paraméternek a skin ID-nek kell lennie (szám)!", player, 255, 0, 0)
        return
    end

    -- Az összes többi elemet (az utolsó előttig) összefűzzük szóközökkel
    -- Ez lesz a bolt neve
    local name = table.concat(args, " ", 1, #args - 1)

    local x, y, z = getElementPosition(player)
    local rx, ry, rz = getElementRotation(player)
    local interior = getElementInterior(player)
    local dimension = getElementDimension(player)

    local query = dbQuery(DBConnection, "INSERT INTO shops (name, skin, posX, posY, posZ, rotX, rotY, rotZ, interior, dimension) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)", name, skin, x, y, z, rx, ry, rz, interior, dimension)
    local result, num_rows, last_id = dbPoll(query, 500)

    if result and last_id then
        outputChatBox("Bolt sikeresen létrehozva (" .. name .. "), ID: " .. last_id, player, 0, 255, 0)
        
        local shopPed = createPed(skin, x, y, z, rz)
        if isElement(shopPed) then
            setElementInterior(shopPed, interior)
            setElementDimension(shopPed, dimension)
            setElementFrozen(shopPed, true)
            setElementData(shopPed, "shopID", last_id)
            setElementData(shopPed, "shopName", name)
        end
    else
        outputChatBox("Hiba: Nem sikerült létrehozni a boltot az adatbázisban", player, 255, 0, 0)
        if query then dbFree(query) end
    end
end)

addCommandHandler("additem", function(player, cmd, shopID, itemIndex, count, price)
    if not shopID or not itemIndex or not count or not price then
        outputChatBox("Használat: /additem [shopID] [itemIndex] [count] [price]", player, 255, 0, 0)
        return
    end

    if not items[itemIndex] then
        outputChatBox("Hiba: Érvénytelen item index!", player, 255, 0, 0)
        return
    end

    local query = dbQuery(DBConnection, "INSERT INTO shopitems (shopId, itemIndex, count, price) VALUES (?, ?, ?, ?)", tonumber(shopID), itemIndex, tonumber(count), tonumber(price))
    local result, num_rows = dbPoll(query, 500)

    if result then
        outputChatBox("Tárgy sikeresen hozzáadva a boltban!", player, 0, 255, 0)
    else
        outputChatBox("Hiba: Nem sikerült hozzáadni a tárgyat az adatbázishoz", player, 255, 0, 0)
        if query then dbFree(query) end
    end
end)

addEvent("requestShopItems", true)
addEventHandler("requestShopItems", root, function(shopID)
    sendShopItemsToClient(source, shopID)
end)

addEvent("requestCartItems", true)
addEventHandler("requestCartItems", root, function(shopID)
    sendCartItemsToClient(source, shopID)
end)

function sendShopItemsToClient(player, shopID)
    local query = dbQuery(DBConnection, "SELECT id, itemIndex, count, price FROM shopitems WHERE shopId = ?", tonumber(shopID))
    local result, num_rows = dbPoll(query, 500)
    if result then
        local itemsData = {}
        for _, row in ipairs(result) do
            table.insert(itemsData, {id = row.id, index = row.itemIndex, count = row.count, price = row.price})
        end
        triggerClientEvent(player, "receiveShopItems", player, itemsData)
    else
        outputDebugString("Hiba: Nem sikerült lekérni a bolt tárgyait az adatbázisból!")
    end
end

function sendCartItemsToClient(player, shopID)
    local query = dbQuery(DBConnection, "SELECT id FROM carts WHERE shop = ? AND serial = ? AND status = 0", tonumber(shopID), getPlayerSerial(player))
    local result = dbPoll(query, 500)
    local cartId = result and result[1] and result[1].id

    if not cartId then
        triggerClientEvent(player, "receiveCartItems", player, {})
        return
    end

    local itemsQuery = dbQuery(DBConnection, "SELECT shopItemId, quantity, price, itemIndex FROM items INNER JOIN shopitems ON items.shopItemId = shopitems.id WHERE cartId = ? AND status = 0", cartId)
    local itemsResult = dbPoll(itemsQuery, 500)
    local cartItemsData = {}

    if itemsResult then
        for _, row in ipairs(itemsResult) do
            table.insert(cartItemsData, {
                shopItemId = row.shopItemId, 
                index = row.itemIndex, 
                quantity = row.quantity, 
                price = row.price
            })
        end
    end
    triggerClientEvent(player, "receiveCartItems", player, cartItemsData)
end

addEvent("addToCart", true)
addEventHandler("addToCart", root, function(shopItemId, shopId)
    print(shopItemId, shopId)
    local query = dbQuery(DBConnection, "SELECT id FROM carts WHERE shop = ? AND serial = ? AND status = 0", tonumber(shopId), tostring(getPlayerSerial(source)))
    local result = dbPoll(query, 500)
    local cartId = result and result[1] and result[1].id

    if not cartId then
        local insertQuery = dbExec(DBConnection, "INSERT INTO carts (shop, serial, status) VALUES (?, ?, 0)", tonumber(shopId), tostring(getPlayerSerial(source)))
        local checkQuery = dbQuery(DBConnection, "SELECT id FROM carts WHERE shop = ? AND serial = ? AND status = 0 LIMIT 1", tonumber(shopId), tostring(getPlayerSerial(source)))
        local checkResult = dbPoll(checkQuery, 500)
        cartId = checkResult and checkResult[1] and checkResult[1].id
    end

    if not cartId then
        outputDebugString("Hiba: Nem sikerült elérni a kosarat!")
        return
    end

    local stockQuery = dbQuery(DBConnection, "SELECT count FROM shopitems WHERE id = ?", shopItemId)
    local stockResult = dbPoll(stockQuery, 500)
    local currentStock = stockResult and stockResult[1] and stockResult[1].count or 0

    local itemCheckQuery = dbQuery(DBConnection, "SELECT id, quantity FROM items WHERE cartId = ? AND shopItemId = ?", cartId, shopItemId)
    local itemCheckResult = dbPoll(itemCheckQuery, 500)

    if itemCheckResult and itemCheckResult[1] then
        local currentQuantity = itemCheckResult[1].quantity
        
        if currentQuantity < currentStock then
            dbExec(DBConnection, "UPDATE items SET quantity = quantity + 1 WHERE id = ?", itemCheckResult[1].id)
            outputChatBox("Mennyiség növelve!", source, 0, 255, 0)
        else
            outputChatBox("Hiba: Nincs több készleten ebből a termékből!", source, 255, 0, 0)
        end
    else
        if currentStock > 0 then
            dbExec(DBConnection, "INSERT INTO items (cartId, shopItemId, quantity, serial) VALUES (?, ?, 1, ?)", cartId, shopItemId, tostring(getPlayerSerial(source)))
            outputChatBox("Termék hozzáadva a kosárhoz!", source, 0, 255, 0)
        else
            outputChatBox("Hiba: Ez a termék elfogyott!", source, 255, 0, 0)
        end
    end
    sendCartItemsToClient(source, shopId)
end)

addEvent("removeFromCart", true)
addEventHandler("removeFromCart", root, function(shopItemId, shopId)
    local query = dbQuery(DBConnection, "SELECT id FROM carts WHERE shop = ? AND serial = ? AND status = 0", tonumber(shopId), tostring(getPlayerSerial(source)))
    local result = dbPoll(query, 500)
    local cartId = result and result[1] and result[1].id
    if not cartId then return end

    local itemCheckQuery = dbQuery(DBConnection, "SELECT id, quantity FROM items WHERE cartId = ? AND shopItemId = ? AND status = 0", cartId, shopItemId)
    local itemCheckResult = dbPoll(itemCheckQuery, 500)

    if itemCheckResult and itemCheckResult[1] then
        if itemCheckResult[1].quantity > 1 then
            dbExec(DBConnection, "UPDATE items SET quantity = quantity - 1 WHERE id = ?", itemCheckResult[1].id)
            outputChatBox("Mennyiség csökkentve!", source, 255, 255, 0)
        else
            dbExec(DBConnection, "UPDATE items SET status = 1 WHERE id = ?", itemCheckResult[1].id)
            outputChatBox("Termék eltávolítva a kosárból!", source, 255, 255, 0)
        end
    end
    sendCartItemsToClient(source, shopId)
end)

addEvent("checkoutCart", true)
addEventHandler("checkoutCart", root, function(shopId)
    local player = source
    local query = dbQuery(DBConnection, "SELECT id FROM carts WHERE shop = ? AND serial = ? AND status = 0", tonumber(shopId), getPlayerSerial(player))
    local result = dbPoll(query, 500)
    local cartId = result and result[1] and result[1].id
    if not cartId then return end

    local itemsQuery = dbQuery(DBConnection, "SELECT items.id, items.shopItemId, items.quantity, shopitems.price, shopitems.count as stock, shopitems.itemIndex FROM items INNER JOIN shopitems ON items.shopItemId = shopitems.id WHERE cartId = ? AND items.status = 0", cartId)
    local itemsResult = dbPoll(itemsQuery, 500)

    if itemsResult and #itemsResult > 0 then
        local totalCost = 0
        local canPurchase = true
        local errorMessage = ""

        for _, row in ipairs(itemsResult) do
            totalCost = totalCost + (row.price * row.quantity)
            
            if row.quantity > row.stock then
                canPurchase = false
                errorMessage = "Hiba: Nincs elég készlet a következő tárgyból: " .. (row.itemIndex or "Ismeretlen")
                break
            end
        end



        if canPurchase then
            for _, row in ipairs(itemsResult) do
                dbExec(DBConnection, "UPDATE shopitems SET count = count - ? WHERE id = ?", row.quantity, row.shopItemId)
                dbExec(DBConnection, "UPDATE items SET status = 1 WHERE id = ?", row.id)
            end     
            
            dbExec(DBConnection, "UPDATE carts SET status = 1 WHERE id = ?", cartId)
            
            outputChatBox("Sikeres vásárlás! Levont összeg: " .. totalCost .. " $", player, 0, 255, 0)
            
            sendCartItemsToClient(player, shopId)
            sendShopItemsToClient(player, shopId)
        else
            outputChatBox(errorMessage, player, 255, 0, 0)
        end
    end
end)