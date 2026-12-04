my @x = (1, 2); my $r = \@x; my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->($$r[0], ($x[0] = 9)), "\n";
