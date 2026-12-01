-- Auto shade "addon" for editor by Gr0x

edf = exports.edf
selectedElement = nil

function updateElement()
	element = exports.editor_main:getSelectedElement()
	if element and element ~= selectedElement and isElement(element) and getElementType(element) == "object" then
		selectedElement = element
		return
	end
	if not isElement(selectedElement) then
		selectedElement = false
	end
end
addEventHandler("onClientRender",root,updateElement)

sheet = {
	["Basic"] = {
		["bal"] = true,
		["jobb"] = true,
		["alul"] = true,
		["elol"] = false,
		["hatul"] = false,
		["box_elol"] = false,
		["box_hatul"] = false,
	},
	["Basic + Crates"] = {
		["bal"] = true,
		["jobb"] = true,
		["alul"] = true,
		["elol"] = false,
		["hatul"] = false,
		["box_elol"] = true,
		["box_hatul"] = true,
	},
	["Every side"] = {
		["bal"] = true,
		["jobb"] = true,
		["alul"] = true,
		["elol"] = true,
		["hatul"] = true,
		["box_elol"] = false,
		["box_hatul"] = false,
	},
	["Only bottom"] = {
		["bal"] = false,
		["jobb"] = false,
		["alul"] = true,
		["elol"] = false,
		["hatul"] = false,
		["box_elol"] = false,
		["box_hatul"] = false,
	},
}

elemid = 3458

sX,sY = guiGetScreenSize()
windowWidth = 400
windowHeight = 200
function createGui()
	mainWindow = guiCreateWindow(sX/2-windowWidth/2,sY/2-windowHeight/2,windowWidth,windowHeight,"Auto shade creator stuff",false)
	list = guiCreateComboBox(5,25,200,100,"Custom",false,mainWindow)
	for q,w in pairs(sheet) do
		guiComboBoxAddItem(list,q)
	end
	darkerButton = guiCreateRadioButton(15,150,200,20,"Darker object",false,mainWindow)
	lighterButton = guiCreateRadioButton(15,130,200,20,"Lighter object",false,mainWindow)
	guiRadioButtonSetSelected(lighterButton,true)
	check = {}
	check["bal"] = guiCreateCheckBox(220,27,170,20,"Left",false,false,mainWindow)
	check["jobb"] = guiCreateCheckBox(220,47,170,20,"Right",false,false,mainWindow)
	check["alul"]= guiCreateCheckBox(220,67,170,20,"Bottom",false,false,mainWindow)
	check["elol"] = guiCreateCheckBox(220,87,170,20,"Front (Shade)",false,false,mainWindow)
	check["hatul"] = guiCreateCheckBox(220,107,170,20,"Back (Shade)",false,false,mainWindow)
	check["box_hatul"] = guiCreateCheckBox(220,127,170,20,"Front (Crate)",false,false,mainWindow)
	check["box_elol"] = guiCreateCheckBox(220,147,170,20,"Back (Crate)",false,false,mainWindow)
	label = guiCreateLabel(15,170,330,17.5,"Button to create objects with: ",false,mainWindow)
	guiLabelSetHorizontalAlign(label,"right",false)
	guiLabelSetVerticalAlign(label,"center")
	label = guiCreateLabel(15,170,330,17.5,"Made by Gr0x",false,mainWindow)
	guiLabelSetVerticalAlign(label,"center")
	keyEdit = guiCreateEdit(345,170,50,17.5,"G",false,mainWindow)
	guiEditSetMaxLength(keyEdit,1)
	guiSetVisible(mainWindow,false)
end
createGui()

function handleKeyPress()
	if isCursorShowing() then
		if selectedElement then
			if getElementType(selectedElement) == "object" then
				if getElementModel(selectedElement) == 8557 or getElementModel(selectedElement) == 8558 or getElementModel(selectedElement) == 3458 then
					tempSheetTable = {}
					for q,w in pairs(check) do
						tempSheetTable[q] = guiCheckBoxGetSelected(w)
					end
					triggerServerEvent("requestAutoShade",resourceRoot,selectedElement,tempSheetTable,elemid)
				end
			end
		end
	end
end

function onKey(character,up)
	if character == "g" and not up and getKeyState("lshift") == true then
		guiSetVisible(mainWindow,not guiGetVisible(mainWindow))
		return
	end
	if not guiGetVisible(mainWindow) and not up then
		if guiGetText(keyEdit) then
			if string.lower(tostring(character)) == string.lower(tostring(guiGetText(keyEdit))) then
				handleKeyPress()
			end
		end
	end
end
addEventHandler("onClientKey",root,onKey)

function onAccept(box)
	if box == list then
		id = guiComboBoxGetSelected(list)
		kivalasztott = guiComboBoxGetItemText(list,id)
		if sheet[kivalasztott] then
			if kivalasztott == "Custom" then
				for q,w in pairs(sheet["Basic"]) do
					guiCheckBoxSetSelected(check[q],false)
				end	
			end
			for q,w in pairs(sheet[kivalasztott]) do
				guiCheckBoxSetSelected(check[q],w)
			end
		end
	end
end
addEventHandler("onClientGUIComboBoxAccepted",list,onAccept)

function onClick(button,state)
	if state == "up" and button == "left" then
		if source then
			if source == lighterButton then
				elemid = 3458
				return
			end			
			if source == darkerButton then
				elemid = 8558
				return
			end
			for q,w in pairs(check) do
				if source == w then
					guiComboBoxSetSelected(list,-1)
					break
				end
			end
			return
		end
	end
end
addEventHandler("onClientGUIClick",root,onClick)