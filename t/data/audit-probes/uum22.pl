my $x = 1; sub f { for my $e (@_) { $e *= 2 } } f($x); print "$x\n"; f(my $t = $x); print "$x\n";
