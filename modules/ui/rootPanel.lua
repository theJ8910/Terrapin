require( "ui.panel" )
require( "layout.fill" )
require( "math2.rect" )

--rootPanel
local c = {}

--Root panels occupy the full space of the given terminal.
--When the terminal resizes, the root panel resizes.
function c:init( terminal )
    self.base.init( self )

    self.layoutHandler     = new.fillLayout()
    self.terminal          = terminal
    self.mouseCapturePanel = nil   --Current panel capturing mouse events
    self.focusPanel        = nil   --Current panel with keyboard focus
    self.heldKeys          = {}    --Table of keys currently being held by the user (keyed by scancode)
    self.clipboard         = nil   --Custom clipboard we can copy/paste with (if this is nil, paste uses whatever's on the user's clipboard).

    self:onTerminalResized()
end

function c:onTerminalResized()
    --Match panel to size of terminal
    local w, h = self.terminal.getSize()
    self:setBounds( new.rect( 0, 0, w, h ) )
end

--Root panels are at the top of the hierarchy
function c:setParent( p )
    return false
end
function c:getParent()
    return nil
end

--Sets the root panel's terminal.
function c:setTerminal( terminal )
    local old = terminal
    self.terminal = terminal

    if old ~= terminal then self:onTerminalResized() end
end

--Returns the root panel's terminal.
function c:getTerminal()
    return self.terminal
end

--Sets the panel currently capturing mouse events.
--Set to nil for normal behavior.
function c:setMouseCapturePanel( mouseCapturePanel )
    self.mouseCapturePanel = mouseCapturePanel
end

--Returns the panel currently capturing mouse events, or nil if nothing is currently capturing.
function c:getMouseCapturePanel()
    return self.mouseCapturePanel
end

--Sets the panel holding keyboard focus.
function c:setFocusPanel( focusPanel )
    if focusPanel ~= nil and not focusPanel:isFocusable() then return end

    local old = self.focusPanel
    self.focusPanel = focusPanel

    --Run onBlur and onFocus events on the previous and new panels, respectively (and in that order)
    if old ~= nil        then old:event( "onBlur" )         end
    if focusPanel ~= nil then focusPanel:event( "onFocus" ) end
end

--Returns the panel currently holding keyboard focus, or nil if nothing is focused.
function c:getFocusPanel()
    return self.focusPanel
end

--Sets whether or not the key with the given scancode is being held.
function c:setKeyHeld( scancode, held )
    self.heldKeys[ scancode ] = held and true or nil
end

--Returns true if the key with the given scancode is held, false otherwise.
function c:getKeyHeld( scancode )
    return self.heldKeys[ scancode ] == true
end

--Returns true if the user is holding the left or right CTRL key.
function c:getCtrlHeld()
    --29 = left CTRL, 157 = right CTRL
    return self.heldKeys[ 29 ] == true or self.heldKeys[ 157 ] == true
end

--Returns true if the user is holding the left or right ALT key.
function c:getAltHeld()
    --56 = left ALT, 184 = right ALT
    return self.heldKeys[ 56 ] == true or self.heldKeys[ 184 ] == true
end

--Returns true if the user is holding the left or right SHIFT key.
function c:getShiftHeld()
    --42 = left SHIFT, 54 = right SHIFT
    return self.heldKeys[ 42 ] == true or self.heldKeys[ 54 ] == true
end

--Sets the contents of the clipboard to the given value.
--clipboard can be nil.
function c:setClipboard( clipboard )
    self.clipboard = clipboard
end

--Returns the contents of the CC clipboard
function c:getClipboard()
    return self.clipboard
end

--Dispatches a paste event.
--text is the data on the user's clipboard.
--If we have data on the CC clipboard, pastes that instead.
function c:dispatchPaste( text )
    local clip = self.clipboard
    if clip ~= nil then text = clip end
    self:keyboardDispatch( "onPaste", text )
end

--Your program should call this when someone performs a mouse-related event at (x, y) on the terminal.
--Returns true if a panel consumed the event, false otherwise.
function c:mouseDispatch( event, x, y, ... )
    local pnl, cX, cY

    --Is a panel currently capturing the mouse?
    local capture = self.mouseCapturePanel
    if capture ~= nil then
        pnl = capture
        cX, cY = capture:screenToLocal( x, y )
    --If not, determine which panel the mouse was hovering, and where this is relative to that panel.
    else
        pnl, cX, cY = self:getPanelAt( x, y )
    end

    if pnl == nil then return false end

    --If we pressed the mouse down on this panel, try to move focus to it.
    if event == "onMouseDown" then self:setFocusPanel( pnl:isFocusable() and pnl or nil ) end

    --Run the event
    return pnl:event( event, cX, cY, ... )
end

--Your program should call this when someone performs a keyboard-related event on the terminal.
--Returns true if a panel consumed the event, false otherwise.
function c:keyboardDispatch( event, ... )
    local focus = self.focusPanel
    if focus ~= nil then
        return focus:event( event, ... )
    end
    return false
end

--Default draw does nothing
function c:draw( context )
    -- local b = self:getBounds()
    -- context:setCharacter( " " )
    -- context:setForeground( colors.white )
    -- context:setBackground( colors.gray )
    -- context:drawRectangle( b.l, b.t, b.r, b.b )
end

class.register( "rootPanel", c, "panel" )
