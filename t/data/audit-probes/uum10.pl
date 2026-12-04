my $x = 1; sub f { $x += 10; $_[0] + $_[1] } my $y = f($x, $x * 2); print "$y $x\n";
