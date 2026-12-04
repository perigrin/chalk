my @x = (1, 2); my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->($x[0], (unshift(@x, 9))), "\n";
