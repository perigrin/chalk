my $x = 1; my $y = 5; my $f = sub { join(",", @_) }; print $f->($x, (($x, $y) = (8, 9))), "\n";
