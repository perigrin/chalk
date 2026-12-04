sub f { my $c = shift; my @e = (7, 8) if $c; scalar @e } print f(1), f(0), "\n";
