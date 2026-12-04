my $x = 1; sub f { $_ *= 2 for @_ } f($x, my $y = 3); print "$x$y\n";
