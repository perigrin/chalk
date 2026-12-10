sub g { return (4, 5, 6) } my $x = g(); my @a = (7, 8); sub h { return @a } my $y = h(); print "$x $y\n";
