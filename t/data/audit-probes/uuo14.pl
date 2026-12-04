sub f { my ($c, @in) = @_; my @e = sort @in if $c; "@e" } print f(1, 3, 1, 2), "\n";
