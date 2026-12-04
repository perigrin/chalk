use v5.38; my $c = 0; sub f($x //= $c++) { $x } f(undef); f(1); f(); say $c;
