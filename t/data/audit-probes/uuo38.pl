my @y = (1, 2); my $x = \@y; sub g { $_[0] = 7; 0 } g(scalar(@$x)); print ref($x) || "notref:$x", "\n";
