my $x = 1; my @q = (\$x); my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->(${$q[0]}, ($x = 9)), "\n";
