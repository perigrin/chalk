my @x = (1, 2); my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->((map { $_ } @x), ($x[0] = 9)), "\n";
