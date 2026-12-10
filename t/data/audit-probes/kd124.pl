sub g { if ($_[0]) { return (1, 2, 3) } my @a = (5, 6); @a } my $x = g(1); my $y = g(0); print "$x $y\n";
