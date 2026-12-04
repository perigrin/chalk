my @x = (3, 1, 2); my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->((sort { $a <=> $b } @x), ($x[1] = 9)), "\n";
