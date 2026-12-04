my $x = 1; sub f { $_[0] . $x++ . $_[0] } print f($x), "\n";
