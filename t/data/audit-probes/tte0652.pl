my $x = 1; my $t; my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->(($t = $x), ($t = 9)), "\n";
