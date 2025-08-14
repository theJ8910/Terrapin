require( "ui.panel" )
require( "util" )

local c = {}

local defaultSize = new.sizeRange( 5, math.huge, 1, 1 )

--Returns a copy of the given string with the given text inserted at the given index.
--The following precondition is expected to be met:
--    1 <= index <= n
local function insertText( str, index, text )
    return string.sub( str, 1, index )..text..string.sub( str, index + 1 )
end

--Returns a copy of the given string with the substring between first and last removed.
--last is optional and defaults to first.
--The following precondition is expected to be met:
--    1 <= first <= last <= n (where n = #str)
local function deleteText( str, first, last )
    if last == nil then last = first end
    return string.sub( str, 1, first - 1 )..string.sub( str, last + 1 )
end

--Returns a copy of the given string with the text between first, last replaced with the given text.
--The following precondition is expected to be met:
--    1 <= first <= last <= n (where n = #str)
local function replaceText( str, first, last, text )
    if last == nil then last = first end
    return string.sub( str, 1, first - 1 )..text..string.sub( str, last + 1 )
end

--Given a string and an index, finds the index of the beginning of the previous word.
local function skipLeft( str, index )
    local indexWord = util.rfind( str, "%W", index )
    if indexWord == nil then return 1 end
    return indexWord + 1
end

--Given a string and an index, finds the index of the end of the next word.
local function skipRight( str, index )
    local indexWord = string.find( str, "%W", index )
    if indexWord == nil then return #str + 1 end
    return indexWord
end

function c:init()
    self.base.init( self )

    self.text        = "" --Text contained in the text box
    self.offset      = 0  --Measure of how far to the right the text box is scrolled.
    self.cursorPos   = 0  --Position of our cursor.
    self.selectFirst = nil --Selection endpoint.
    self.selectLast  = nil --Selection endpoint.
    self.listeners   = {}
    self:setSizeRange( defaultSize )
end

function c:isFocusable()
    return true
end

function c:addTextListener( listener )
    self.listeners[ listener ] = true
end

function c:removeTextListener( listener )
    self.listeners[ listener ] = nil
end

function c:eventTextChanged()
    for k,_ in pairs( self.listeners ) do
        local success, err = pcall( k, self, self.text )
        if not success then print( err ) end
    end
end

function c:setText( text )
    local old = self.text
    self.text = text

    if self.text ~= old then
        --this is
        --    [is_ ]
        --     01234
        local len = #text
        local w = self:getBounds():getWidth()

        --After changing the text, are we scrolled too far to the right?
        --If so, scroll left enough so we're once again fully utilizing the available space.
        local offset = self:getOffset()
        local afterOffset = len - offset + 1
        if offset > 0 and afterOffset < w then self:setOffset( offset - ( w - afterOffset ) ) end

        --Is the cursor at an invalid position now? If so, reposition it.
        if self.cursorPos > len then self:setCursorPos( len ) end

        self:redraw()
        self:eventTextChanged()
    end
end

function c:getText()
    return self.text
end

--Sets the indices of the first and last selected characters.
function c:setSelection( first, last )
    local oldFirst = self.selectFirst
    local oldLast = self.selectLast
    self.selectFirst = first
    self.selectLast  = last

    if oldFirst ~= first or oldLast ~= last then
        self:redraw()
    end
end

--Clears the selection.
function c:clearSelection()
    self.selectFirst = nil
    self.selectLast  = nil
end

--Returns the indicies of the first and last selected characters.
--Returns nil, nil if nothing is selected.
function c:getSelection()
    return self.selectFirst, self.selectLast
end

--Returns the selected text.
--Returns "" if nothing is selected.
function c:getSelectedText()
    if self.selectFirst == nil then return "" end
    return string.sub( self:getText(), self.selectFirst, self.selectLast )
end

function c:setCursorPos( cursorPos )
    --The cursor must be over a character or the empty space after the text
    cursorPos = util.clamp( cursorPos, 0, #self.text )

    local old = self.cursorPos
    self.cursorPos = cursorPos

    if old ~= cursorPos then
        --If the cursor is outside of the textbox, modify the offset enough so it isn't
        local w = self:getBounds():getWidth()

        local relCursorPos = cursorPos - self.offset
        if relCursorPos     <  0 then self:setOffset( self.offset + relCursorPos )
        elseif relCursorPos >= w then self:setOffset( self.offset + ( 1 + relCursorPos - w ) )
        end

        --Change the onscreen cursor's location if we're currently focused
        local root = self:getRoot()
        if root:getFocusPanel() ~= self then return end

        local terminal = root:getTerminal()
        local x, y = self:localToScreen( cursorPos - self.offset, 0 )

        --Note: terminal uses a coordinate system that starts at 1.
        terminal.setCursorPos( x + 1, y + 1 )
    end
end

--Returns the position of the cursor number between [ 0, n ]
function c:getCursorPos()
    return self.cursorPos
end

function c:setOffset( offset )
    local old = self.offset
    self.offset = offset

    if old ~= self.offset then
        self:redraw()
    end
end

function c:getOffset()
    return self.offset
end

function c:onMouseDown( x, y, button )
    if button ~= 1 then return false end
    self:setCursorPos( self.offset + x )
    return true
end

function c:onKeyDown( scancode, held, ctrl, alt, shift )
    if alt then return true end --No key combos involving ALT.

    local pos = self:getCursorPos()
    if ctrl then
        --CTRL + SHIFT + Key
        if shift then
            if     scancode == 203 then --203 = Left Arrow; Word-select left
                self:setCursorPos( pos - 1 )
            elseif scancode == 205 then --205 = Right Arrow; Word-select right
                self:setCursorPos( pos + 1 )
            elseif scancode == 199 then --199 = Home; Select from cursor to first character
                self:setCursorPos( 0 )
            elseif scancode == 207 then --207 = End; Select from cursor to last character
                self:setCursorPos( #self:getText() )
            end
        --CTRL + Key
        else
            --Note: CTRL + V is handled by onPaste.
            if     scancode == 46  then --46 = C; Copy
                print( "Selection copied..." )
            elseif scancode == 30  then --30 = A; Select All
                print( "Select all..." )
                self:setCursorPos( #self:getText() )
            elseif scancode == 203 then --203 = Left Arrow; Skip left
                self:setCursorPos( skipLeft( self:getText(), pos ) - 1 )
            elseif scancode == 205 then --205 = Right Arrow; Skip right
                self:setCursorPos( skipRight( self:getText(), pos + 2 ) - 1 )
            elseif scancode == 199 then --199 = Home; Move to first character
                self:setCursorPos( 0 )
            elseif scancode == 207 then --207 = End; Move to last character
                self:setCursorPos( #self:getText() )
            elseif scancode == 14  then --14  = backspace; Delete word left
                if pos > 0 then
                    local left = skipLeft( self:getText(), pos )
                    self:setCursorPos( left - 1 )
                    self:setText( deleteText( self:getText(), left, pos ) )
                end
            elseif scancode == 211 then --211 = delete; Delete word right
                if pos < #self:getText() then
                    local right = skipRight( self:getText(), pos + 2 )
                    self:setText( deleteText( self:getText(), pos + 1, right - 1 ) )
                end
            end
        end
    --SHIFT + Key
    elseif shift then
        if     scancode == 203 then --203 = Left Arrow; Select to right
            self:setCursorPos( self:getCursorPos() - 1 )
        elseif scancode == 205 then --205 = Right Arrow; Select to left
            self:setCursorPos( self:getCursorPos() + 1 )
        elseif scancode == 199 then --199 = Home; Select from cursor to beginning of line
            self:setCursorPos( 0 )
        elseif scancode == 207 then --207 = End; Select from cursor to end of line
            self:setCursorPos( #self:getText() )
        end
    --Key
    else
        if     scancode == 203 then --203 = left arrow; Move left
            self:setCursorPos( pos - 1 )
        elseif scancode == 205 then --205 = right arrow; Move right
            self:setCursorPos( pos + 1 )
        elseif scancode == 14  then --14  = backspace; Delete left
            self:setCursorPos( pos - 1 )
            self:setText( deleteText( self:getText(), pos ) )
        elseif scancode == 211 then --211 = delete; Delete right
            self:setText( deleteText( self:getText(), pos + 1 ) )
        elseif scancode == 199 then --199 = home; Move to beginning of line
            self:setCursorPos( 0 )
        elseif scancode == 207 then --207 = end; Move to end of line
            self:setCursorPos( #self:getText() )
        end
    end

    return true
end

function c:onCharacterTyped( char, ctrl, alt, shift )
    if ctrl or alt then return false end
    local cursor  = self.cursorPos

    self:setText( insertText( self:getText(), cursor, char ) )
    self:setCursorPos( cursor + 1 )
    return true
end

function c:onPaste( contents )
    if type( contents ) ~= "string" then return true end

    local cursor  = self:getCursorPos()
    self:setText( insertText( self:getText(), cursor, contents ) )
    self:setCursorPos( cursor + #contents )
    return true
end

function c:onFocus()
    local terminal = self:getRoot():getTerminal()
    local x, y = self:localToScreen( self.cursorPos - self.offset, 0 )

    --Note: terminal uses a coordinate system that starts at 1.
    terminal.setCursorPos( x + 1, y + 1 )
    terminal.setCursorBlink( true )

    return true
end

function c:onBlur()
    local terminal = self:getRoot():getTerminal()
    terminal.setCursorBlink( false )
    return true
end

function c:draw( context )
    local w, h = self:getBounds():getSize()
    context:setCharacter( " " )
    context:setForeground( colors.white )
    context:setBackground( colors.black )
    context:drawRectangle( 0, 0, w, h )
    context:drawText( -self.offset, 0, self.text )
end

class.register( "textbox", c, "panel" )
