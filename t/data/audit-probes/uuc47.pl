our $x = 1; sub f { our $x; $x++ } f(); print "$x\n";
