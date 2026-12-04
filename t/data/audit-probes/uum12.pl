my $x = 1; sub f { my ($a) = @_; $a++; $_[0] *= 2; $a } print f($x), $x, "\n";
