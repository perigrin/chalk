my $x = 1; my $y = 5; my $f = sub { join(",", @_) }; print $f->((($x, $y) = ($y, $x)), $x, $y), "\n";
