Version 4
SymbolType CELL
LINE Normal 0 0 24 0
LINE Normal 72 0 96 0
RECTANGLE Normal 24 -12 72 12
LINE Normal 24 0 72 0
WINDOW 0 48 -16 Bottom 2
WINDOW 3 48 16 Top 2
SYMATTR Prefix X
SYMATTR Value FUSE
SYMATTR SpiceLine Irated=2 tau=100m
SYMATTR Description Behavioural fuse: opens (latched) when the filtered I^2 exceeds Irated^2. tau = thermal time constant.
PIN 0 0 NONE 0
PINATTR PinName A
PINATTR SpiceOrder 1
PIN 96 0 NONE 0
PINATTR PinName B
PINATTR SpiceOrder 2
