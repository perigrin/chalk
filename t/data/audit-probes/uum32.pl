my ($p, $q) = (1, 2); sub f { ($_[0], $_[1]) = ($_[1], $_[0]) } f($p, $q); print "$p$q\n"; sub g { @_ = reverse @_; "@_" } print g($p, $q), "$p$q\n";
