my ($s) = ("abc"); sub f { "@_" } print f((my $z = $s . "d"), $z = 5), "\n";
