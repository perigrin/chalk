my @a = (1, 2, 3, 4); splice(@a, 1, 2, 'm'); my $r = \@a; splice(@$r, 0, 1); print "@a\n";
