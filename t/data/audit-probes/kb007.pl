our $c = 0; sub f { $c += shift; return $c } my @r = map { f($_) } 1 .. 4; print "@r $c\n";
