my @a; sub g { @a = (1, 2) } sub h { my ($x, $y) = @_ } my $x = g(); my $y = h(5, 6, 7); print "$x $y\n";
