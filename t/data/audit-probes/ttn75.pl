my $x = 1; my $y = 5; my $f = sub { join(",", @_) }; print $f->($x, (($x, $y) = ($y, $x)), (($x, $y) = ($y, $x))), "\n";
