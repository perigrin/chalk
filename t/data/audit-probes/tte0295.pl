my @x = (1, 2); my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->(@x[0, 1], ($x[1] = 9)), "\n";
