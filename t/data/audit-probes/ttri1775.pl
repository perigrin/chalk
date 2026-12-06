use strict; my %h; sub f { } f(@{$h{a}}); print exists $h{a} ? "viv" : "no", "\n";
