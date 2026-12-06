use strict; my %h; sub f { my $x = $_[0] } f($h{a}{b}); print exists $h{a} ? "viv" : "no", exists $h{a}{b} ? "viv" : "no", "\n";
