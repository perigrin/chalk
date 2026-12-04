my $x = 1; my $y = 5; my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->($x, (($x, $y) = ($y, $x))), "\n";
