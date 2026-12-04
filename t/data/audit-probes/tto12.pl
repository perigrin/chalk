my $x = 1; sub h { undef $x } sub g { h(); $_[0] // "u" } print g($x), "\n";
