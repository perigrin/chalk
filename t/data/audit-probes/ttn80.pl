my $x = 1; my $y = 5; my $c = (($x, $y) = ($y, $x)); my @r = (($x, $y) = ($y, $x)); print "$c@r$x$y\n";
