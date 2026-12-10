sub g { my @x = (1, 2, 3) } sub h { (1) x 3 } my $x = g(); my @y = h(); my $z = h(); print "$x @y $z\n";
