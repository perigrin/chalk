sub f { my %o = (a => 1, @_); join ",", map { "$_$o{$_}" } sort keys %o } print f(), f(a => 2, b => 3), "\n";
