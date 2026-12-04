my @x = (1, 2); my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->((grep { 1 } @x), ($x[0] = 9)), "\n";
