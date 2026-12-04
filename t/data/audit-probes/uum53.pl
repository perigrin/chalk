my @a = (0) x 3; my $r = \@a; push @a, 1; $r->[0] = 5; my @b = (@a) x 2; my ($x, $y, @z) = (0) x 5; my $n = () = (0) x 4; my $s = join "-", (1) x 3; print "@a|", scalar(@b), "|$x$y@z|$n|$s\n";
