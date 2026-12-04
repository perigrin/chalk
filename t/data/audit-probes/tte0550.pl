my $x = 1; my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->(scalar($x), ($x = 9)), "\n";
