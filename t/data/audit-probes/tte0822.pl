my ($x, $y) = (1, 2); my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->(($x, $y), ($y = 9)), "\n";
