sub f { my $c = shift; my @e = split /,/, "a,b" if $c; "@e" } print f(1), "\n";
