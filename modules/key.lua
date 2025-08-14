--File containing enums for Computercraft scancodes (for more readable code).
--Example usage:
--    require( "key.lua" )
--    function c:onKeyDown( scancode, held, ctrl, alt, shift )
--        if     scancode == key.F1 then self:doSomething()
--        elseif scancode == key.F2 then self:doSomethingElse()
--        end
--    end
ESCAPE       = 1
DIGIT_1      = 2   -- 1 and !
DIGIT_2      = 3   -- 2 and @
DIGIT_3      = 4   -- 3 and #
DIGIT_4      = 5   -- 4 and $
DIGIT_5      = 6   -- 5 and %
DIGIT_6      = 7   -- 6 and ^
DIGIT_7      = 8   -- 7 and &
DIGIT_8      = 9   -- 8 and *
DIGIT_9      = 10  -- 9 and (
DIGIT_0      = 11  -- 0 and )
DASH         = 12  -- - and _
EQUALS       = 13  -- = and +
BACKSPACE    = 14
TAB          = 15
Q            = 16
W            = 17
E            = 18
R            = 19
T            = 20
Y            = 21
U            = 22
I            = 23
O            = 24
P            = 25
LBRACKET     = 26
RBRACKET     = 27
ENTER        = 28  --Used for both main enter and numpad enter
LCTRL        = 29
A            = 30
S            = 31
D            = 32
F            = 33
G            = 34
H            = 35
J            = 36
K            = 37
L            = 38
SEMICOLON    = 39  -- ; and :
QUOTE        = 40  -- ' and "
TILDE        = 41  -- ` and ~
LSHIFT       = 42
BACKSLASH    = 43  -- \ and |
Z            = 44
X            = 45
C            = 46
V            = 47
B            = 48
N            = 49
M            = 50
COMMA        = 51
PERIOD       = 52
SLASH        = 53
RSHIFT       = 54
MULTIPLY     = 55  -- Numpad *
LALT         = 56
SPACE        = 57
CAPS_LOCK    = 58
F1           = 59
F2           = 60
F3           = 61
F4           = 62
F5           = 63
F6           = 64
F7           = 65
F8           = 66
F9           = 67
F10          = 68
NUM_LOCK     = 69
SCROLL_LOCK  = 70
NUMPAD_7     = 71
NUMPAD_8     = 72
NUMPAD_9     = 73
SUBTRACT     = 74  -- Numpad -
NUMPAD_4     = 75
NUMPAD_5     = 76
NUMPAD_6     = 77
ADD          = 78  -- Numpad +
NUMPAD_1     = 79
NUMPAD_2     = 80
NUMPAD_3     = 81
NUMPAD_0     = 82
DECIMAL      = 83  -- Numpad .

F11          = 87
F12          = 88

RCTRL        = 157

DIVIDE       = 181 -- Numpad /

PRINT_SCREEN = 183
RALT         = 184

PAUSE        = 197

HOME         = 199
UP           = 200
PAGE_UP      = 201

LEFT         = 203

RIGHT        = 205

END          = 207
DOWN         = 208
PAGE_DOWN    = 209
INSERT       = 210
DELETE       = 211

LSYSTEM      = 219 -- Windows / Command / Super key
RSYSTEM      = 220 -- Windows / Command / Super key
MENU         = 221

local names = {
    [ESCAPE]       = "Escape",
    [DIGIT_1]      = "1",
    [DIGIT_2]      = "2",
    [DIGIT_3]      = "3",
    [DIGIT_4]      = "4",
    [DIGIT_5]      = "5",
    [DIGIT_6]      = "6",
    [DIGIT_7]      = "7",
    [DIGIT_8]      = "8",
    [DIGIT_9]      = "9",
    [DIGIT_0]      = "0",
    [DASH]         = "Dash",
    [EQUALS]       = "Equals",
    [BACKSPACE]    = "Backspace",
    [TAB]          = "Tab",
    [Q]            = "Q",
    [W]            = "W",
    [E]            = "E",
    [R]            = "R",
    [T]            = "T",
    [Y]            = "Y",
    [U]            = "U",
    [I]            = "I",
    [O]            = "O",
    [P]            = "P",
    [LBRACKET]     = "Left Square Bracket",
    [RBRACKET]     = "Right Square Bracket",
    [ENTER]        = "Enter",
    [LCTRL]        = "Left Control",
    [A]            = "A",
    [S]            = "S",
    [D]            = "D",
    [F]            = "F",
    [G]            = "G",
    [H]            = "H",
    [J]            = "J",
    [K]            = "K",
    [L]            = "L",
    [SEMICOLON]    = "Semicolon",
    [QUOTE]        = "Quote",
    [TILDE]        = "Tilde",
    [LSHIFT]       = "Left Shift",
    [BACKSLASH]    = "Backslash",
    [Z]            = "Z",
    [X]            = "X",
    [C]            = "C",
    [V]            = "V",
    [B]            = "B",
    [N]            = "N",
    [M]            = "M",
    [COMMA]        = "Comma",
    [PERIOD]       = "Period",
    [SLASH]        = "Slash",
    [RSHIFT]       = "Right Shift",
    [MULTIPLY]     = "Multiply",
    [LALT]         = "Left Alt",
    [SPACE]        = "Space",
    [CAPS_LOCK]    = "Caps Lock",
    [F1]           = "F1",
    [F2]           = "F2",
    [F3]           = "F3",
    [F4]           = "F4",
    [F5]           = "F5",
    [F6]           = "F6",
    [F7]           = "F7",
    [F8]           = "F8",
    [F9]           = "F9",
    [F10]          = "F10",
    [NUM_LOCK]     = "Num Lock",
    [SCROLL_LOCK]  = "Scroll Lock",
    [NUMPAD_7]     = "Numpad 7",
    [NUMPAD_8]     = "Numpad 8",
    [NUMPAD_9]     = "Numpad 9",
    [SUBTRACT]     = "Subtract",
    [NUMPAD_4]     = "Numpad 4",
    [NUMPAD_5]     = "Numpad 5",
    [NUMPAD_6]     = "Numpad 6",
    [ADD]          = "Add",
    [NUMPAD_1]     = "Numpad 1",
    [NUMPAD_2]     = "Numpad 2",
    [NUMPAD_3]     = "Numpad 3",
    [NUMPAD_0]     = "Numpad 0",
    [DECIMAL]      = "Decimal",

    [F11]          = "F11",
    [F12]          = "F12",

    [RCTRL]        = "Right Control",

    [DIVIDE]       = "Divide",

    [PRINT_SCREEN] = "Print Screen",
    [RALT]         = "Right Alt",

    [PAUSE]        = "Pause",

    [HOME]         = "Home",
    [UP]           = "Up",
    [PAGE_UP]      = "Page Up",

    [LEFT]         = "Left",

    [RIGHT]        = "Right",

    [END]          = "End",
    [DOWN]         = "Down",
    [PAGE_DOWN]    = "Page Down",
    [INSERT]       = "Insert",
    [DELETE]       = "Delete",

    [LSYSTEM]      = "Left System",
    [RSYSTEM]      = "Right System",
    [MENU]         = "Menu"
}

--Returns a name for the key with the given scancode or "Unknown" if the scancode isn't recognized.
function getName( scancode )
    return names[ scancode ] or "Unknown"
end
