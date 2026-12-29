use v5.42; no warnings;
our $x = 1; END { print "x$x\n" } sub f { local $x = 2; exit 0 } f();
