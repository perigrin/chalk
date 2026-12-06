my $x = 1; my $y = 5; sub f { join(",", @_) } my @l = ((($x, $y) = ($y, $x)), $x); print "@l\n";
