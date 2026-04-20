local screenW, screenH = guiGetScreenSize()
local boxW, boxH = 500, 650
local boxX, boxY = screenW/2 - boxW/2, screenH/2 - boxH/2

local shop = {} -- {id, name}
local shopItems = {} -- {index, count, price}
local cartItems = {} -- {{index, count}}
local shopItemsScrollOffset = 0;
local cartItemsScrollOffset = 0;

local shopMenu = "items"; -- items, cart
local shopMenuStatus = false

function renderShop()
    dxDrawRectangle(boxX-1, boxY-1, boxW+2, boxH+2, tocolor(30, 30, 30, 200))
    dxDrawRectangle(boxX, boxY, boxW, boxH, tocolor(20, 20, 20, 200))
    dxDrawRectangle(boxX, boxY, boxW, 30, tocolor(0, 0, 0, 100))
    
    if shopMenu == "items" then
        dxDrawText(shop.name, boxX, boxY, boxX + boxW, boxY + 30, tocolor(255, 255, 255), 1.5, "default-bold", "center", "center")
        if isInSlot(boxX+5, boxY+5, 100, 20) then
            dxDrawRectangle(boxX+5, boxY+5, 100, 20, tocolor(0, 120, 255, 255))
        else
            dxDrawRectangle(boxX+5, boxY+5, 100, 20, tocolor(0, 120, 255, 200))
        end
        dxDrawText("Bezárás", boxX+5, boxY+5, boxX + 105, boxY + 25, tocolor(255, 255, 255), 1.0, "default", "center", "center")
        for i = 1 + shopItemsScrollOffset, math.min(#shopItems, shopItemsScrollOffset + 19) do
            
            local item = shopItems[i]
            dxDrawRectangle(boxX, boxY + (i - shopItemsScrollOffset) * 31, boxW, 30, tocolor(40, 40, 40, 180))
            dxDrawText(items[item.index].name .. " #949494Készlet: " .. item.count, boxX + 10, boxY + (i - shopItemsScrollOffset) * 31, boxX + boxW, boxY + 61 + (i - 1 - shopItemsScrollOffset) * 31, tocolor(255, 255, 255), 1.3, "default", "left", "center", true, true, true, true)
            dxDrawText(item.price .. " $", boxX + 10, boxY + (i - shopItemsScrollOffset) * 31, boxX + boxW - 10 - 5 - 100, boxY + 61 + (i - 1 - shopItemsScrollOffset) * 31, tocolor(255, 255, 255), 1.3, "default", "right", "center")
            if item.count <= 0 then
                dxDrawRectangle(boxX + boxW - 10 - 100, boxY + (i - shopItemsScrollOffset) * 31 + 5, 100, 20, tocolor(0, 120, 255, 100))
                dxDrawText("Nincs készleten", boxX + boxW - 10 - 100, boxY + (i - shopItemsScrollOffset) * 31 + 5, boxX + boxW - 10, boxY + (i - shopItemsScrollOffset) * 31 + 25, tocolor(255, 255, 255), 1.0, "default", "center", "center")
            else
                if isInSlot(boxX + boxW - 10 - 100, boxY + (i - shopItemsScrollOffset) * 31 + 5, 100, 20) then
                    dxDrawRectangle(boxX + boxW - 10 - 100, boxY + (i - shopItemsScrollOffset) * 31 + 5, 100, 20, tocolor(0, 120, 255, 255))
                else
                    dxDrawRectangle(boxX + boxW - 10 - 100, boxY + (i - shopItemsScrollOffset) * 31 + 5, 100, 20, tocolor(0, 120, 255, 200))
                end
                dxDrawText("Kosárba", boxX + boxW - 10 - 100, boxY + (i - shopItemsScrollOffset) * 31 + 5, boxX + boxW - 10, boxY + (i - shopItemsScrollOffset) * 31 + 25, tocolor(255, 255, 255), 1.0, "default", "center", "center")
            end
        end
        dxDrawRectangle(boxX, boxY+620, boxW, 30, tocolor(0, 0, 0, 100))

        dxDrawText("Kosár tartalma: " .. #cartItems, boxX+10, boxY+620, boxX + boxW, boxY + 650, tocolor(255, 255, 255), 1.5, "default-bold", "left", "center")
        if isInSlot(boxX + boxW - 10 - 110, boxY + 620 + 5, 110, 20) then
            dxDrawRectangle(boxX + boxW - 10 - 110, boxY + 620 + 5, 110, 20, tocolor(0, 120, 255, 255))
        else
            dxDrawRectangle(boxX + boxW - 10 - 110, boxY + 620 + 5, 110, 20, tocolor(0, 120, 255, 200))
        end
        dxDrawText("Kosár megtekintés", boxX + boxW - 10 - 110, boxY + 620 + 5, boxX + boxW - 10, boxY + 620 + 25, tocolor(255, 255, 255), 1.0, "default", "center", "center")
    elseif shopMenu == "cart" then
        dxDrawText("Kosár tartalma", boxX, boxY, boxX + boxW, boxY + 30, tocolor(255, 255, 255), 1.5, "default-bold", "center", "center")
        if isInSlot(boxX+5, boxY+5, 100, 20) then
            dxDrawRectangle(boxX+5, boxY+5, 100, 20, tocolor(0, 120, 255, 255))
        else
            dxDrawRectangle(boxX+5, boxY+5, 100, 20, tocolor(0, 120, 255, 200))
        end
        dxDrawText("Vissza a boltba", boxX+5, boxY+5, boxX + 105, boxY + 25, tocolor(255, 255, 255), 1.0, "default", "center", "center")
        for i = 1 + cartItemsScrollOffset, math.min(#cartItems, cartItemsScrollOffset + 19) do
            
            local item = cartItems[i]
            dxDrawRectangle(boxX, boxY + (i - cartItemsScrollOffset) * 31, boxW, 30, tocolor(40, 40, 40, 180))
            dxDrawText(items[item.index].name .. " - " .. item.quantity .. " db", boxX + 10, boxY + (i - cartItemsScrollOffset) * 31, boxX + boxW, boxY + 61 + (i - 1 - cartItemsScrollOffset) * 31, tocolor(255, 255, 255), 1.3, "default", "left", "center")
            dxDrawText("#949494" .. item.price .. " $/db #ffffff" .. item.quantity * item.price .. " $", boxX + 10, boxY + (i - cartItemsScrollOffset) * 31, boxX + boxW - 10 - 5 - 60, boxY + 61 + (i - 1 - cartItemsScrollOffset) * 31, tocolor(255, 255, 255), 1.3, "default", "right", "center", true, true, true, true)

            if isInSlot(boxX + boxW - 10 - 60, boxY + (i - cartItemsScrollOffset) * 31 + 5, 60, 20) then
                dxDrawRectangle(boxX + boxW - 10 - 60, boxY + (i - cartItemsScrollOffset) * 31 + 5, 60, 20, tocolor(255, 0, 0, 255))
            else
                dxDrawRectangle(boxX + boxW - 10 - 60, boxY + (i - cartItemsScrollOffset) * 31 + 5, 60, 20, tocolor(255, 0, 0, 200))
            end
            dxDrawText("Törlés", boxX + boxW - 10 - 60, boxY + (i - cartItemsScrollOffset) * 31 + 5, boxX + boxW - 10, boxY + (i - cartItemsScrollOffset) * 31 + 25, tocolor(255, 255, 255), 1.0, "default", "center", "center")
        end
        dxDrawRectangle(boxX, boxY+620, boxW, 30, tocolor(0, 0, 0, 100))
        dxDrawText("Összesen: " .. calculateCartTotal() .. " $", boxX+10, boxY+620, boxX + boxW, boxY + 650, tocolor(255, 255, 255), 1.5, "default-bold", "left", "center")
        if isInSlot(boxX + boxW - 10 - 110, boxY + 620 + 5, 110, 20) then
            dxDrawRectangle(boxX + boxW - 10 - 110, boxY + 620 + 5, 110, 20, tocolor(0, 120, 255, 255))
        else
            dxDrawRectangle(boxX + boxW - 10 - 110, boxY + 620 + 5, 110, 20, tocolor(0, 120, 255, 200))
        end
        dxDrawText("Fizetés", boxX + boxW - 10 - 110, boxY + 620 + 5, boxX + boxW - 10, boxY + 620 + 25, tocolor(255, 255, 255), 1.0, "default", "center", "center")
    end
end
--addEventHandler("onClientRender", root, renderShop)

function calculateCartTotal()
    local total = 0
    for _, item in ipairs(cartItems) do
        total = total + (item.price * item.quantity)
    end
    return total
end

function keyShop(button, press)
    if not press then return end

    if shopMenu == "items" then
        if button == "mouse_wheel_up" then
            shopItemsScrollOffset = math.max(0, shopItemsScrollOffset - 1)
        elseif button == "mouse_wheel_down" then
            if #shopItems > 19 then
                shopItemsScrollOffset = math.min(#shopItems - 19, shopItemsScrollOffset + 1)
            end
        end
    elseif shopMenu == "cart" then
        if button == "mouse_wheel_up" then
            cartItemsScrollOffset = math.max(0, cartItemsScrollOffset - 1)
        elseif button == "mouse_wheel_down" then
            if #cartItems > 19 then
                cartItemsScrollOffset = math.min(#cartItems - 19, cartItemsScrollOffset + 1)
            end
        end
    end
end

function clickShop(button, state, x, y)
    if button == "left" and state == "down" then
        if shopMenu == "items" then
            for i = 1 + shopItemsScrollOffset, math.min(#shopItems, shopItemsScrollOffset + 19) do
                if shopItems[i].count > 0 then
                    if isInSlot(boxX + boxW - 10 - 100, boxY + (i - shopItemsScrollOffset) * 31 + 5, 100, 20) then
                        triggerServerEvent("addToCart", localPlayer, shopItems[i].id, shop.id)
                        return
                    end
                end
            end
            if isInSlot(boxX + boxW - 10 - 110, boxY + 620 + 5, 110, 20) then
                shopMenu = "cart"
            end
            if isInSlot(boxX+5, boxY+5, 100, 20) then
                removeEventHandler("onClientRender", root, renderShop)
                removeEventHandler("onClientKey", root, keyShop)
                removeEventHandler("onClientClick", root, clickShop)
                shopMenuStatus = false
                return
            end
        elseif shopMenu == "cart" then
            if isInSlot(boxX+5, boxY+5, 100, 20) then
                shopMenu = "items"
                return
            end
            for i = 1 + cartItemsScrollOffset, math.min(#cartItems, cartItemsScrollOffset + 19) do
                if isInSlot(boxX + boxW - 10 - 60, boxY + (i - cartItemsScrollOffset) * 31 + 5, 60, 20) then
                    triggerServerEvent("removeFromCart", localPlayer, cartItems[i].shopItemId, shop.id)
                    return
                end
            end
             if isInSlot(boxX + boxW - 10 - 110, boxY + 620 + 5, 110, 20) then
                triggerServerEvent("checkoutCart", localPlayer, shop.id)
                return
             end
        end
    end
end

function ObjectClick( button, state, absoluteX, absoluteY, worldX, worldY, worldZ, clickedElement )
	if clickedElement and getElementType(clickedElement) == "ped" and button == "left" and state == "down" and getElementData(clickedElement,"shopID") then
		local pX,pY,pZ = getElementPosition(localPlayer)
		if getDistanceBetweenPoints3D(pX,pY,pZ,worldX,worldY,worldZ) <= 2 then
            if shopMenuStatus then return end
            shopMenuStatus = true
            triggerServerEvent("requestShopItems", localPlayer, getElementData(clickedElement,"shopID"))
            triggerServerEvent("requestCartItems", localPlayer, getElementData(clickedElement,"shopID"))
            addEventHandler("onClientRender", root, renderShop)
            addEventHandler("onClientClick", root, clickShop)
            addEventHandler("onClientKey", root, keyShop)
            shopMenu = "items"
            shop = {id = getElementData(clickedElement, "shopID"), name = getElementData(clickedElement, "shopName")}
		end
	end
end
addEventHandler ("onClientClick",getRootElement(),ObjectClick)

addEvent("receiveShopItems", true)
addEventHandler("receiveShopItems", root, function(itemsData)
    shopItems = itemsData
    
end)

addEvent("receiveCartItems", true)
addEventHandler("receiveCartItems", root, function(itemsData)
    cartItems = itemsData
end)

bindKey("backspace", "down", function()
 	if shopMenu == "cart" then
        shopMenu = "items"
    elseif shopMenu == "items" then
        removeEventHandler("onClientRender", root, renderShop)
        removeEventHandler("onClientKey", root, keyShop)
        removeEventHandler("onClientClick", root, clickShop)
        shopMenuStatus = false
    end
end)

bindKey("m", "down", function()
 	showCursor(not isCursorShowing())
end)

function inBox(dX, dY, dSZ, dM, eX, eY)
	if(eX >= dX and eX <= dX+dSZ and eY >= dY and eY <= dY+dM) then
		return true
	else
		return false
	end
end

function isInSlot(xS,yS,wS,hS)
	if(isCursorShowing()) then
		XY = {guiGetScreenSize()}
		local cursorX, cursorY = getCursorPosition()
		cursorX, cursorY = cursorX*XY[1], cursorY*XY[2]
		if(inBox(xS,yS,wS,hS, cursorX, cursorY)) then
			return true
		else
			return false
		end
	end
end