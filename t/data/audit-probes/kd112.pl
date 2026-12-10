sub g { (4, 5, 6)[1, 2] } my @a = (7, 8, 9); sub h { @a[0, 1] } my $x = g(); my $y = h(); print "$x $y\n";
