my $x = 1; my $y = 5; my $f = sub { join(",", @_) }; print $f->($x, (my ($p, $q) = ($y, $x))), "\n";
