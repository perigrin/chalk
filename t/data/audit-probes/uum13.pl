my $x = 1; sub g { $_[0]++ } sub f { g($_[0]); g(@_); $_[0] } print f($x), $x, "\n";
