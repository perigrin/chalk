my $x = 1; sub f { $x = 9; $_[0] } print f($x + 0), "\n"; $x = 1; print f("$x"), "\n"; $x = 1; print f($x . ""), "\n";
