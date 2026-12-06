use strict; my %h; sub f { $_[0] = 1 } f($h{a}); print exists $h{a} ? "viv" : "no", "\n";
