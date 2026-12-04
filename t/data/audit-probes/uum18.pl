my $s = "a"; sub f { $s .= "b"; $_[0] } print f($s), f("$s"), f($s . ""), f(lc $s), "\n";
