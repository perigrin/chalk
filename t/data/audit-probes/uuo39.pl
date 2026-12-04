my $x = [1, 2]; sub g { length $_[0] } print g(scalar(@$x)), "\n";
