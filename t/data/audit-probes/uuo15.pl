sub f { my $c = shift; my @e = (1) x 3 if $c; "@e" } print f(1), "\n";
