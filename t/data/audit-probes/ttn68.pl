my $x = 1; my $y = 5; my $f = sub { join(",", @_) }; print $f->($y, (($x, $y) = ($y, $x))), "\n";
