sub f { my $c = shift; my @e = @_ if $c; "@e" } print f(1, 5, 6), "\n";
