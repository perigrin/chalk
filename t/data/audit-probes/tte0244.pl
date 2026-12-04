my @x = (1, 2); my $i = 0; my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->($x[$i], ($x[0] = 9)), "\n";
