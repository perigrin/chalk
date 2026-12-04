my $x = 1; my @q = (\$x); my $g = sub { $x = 9; join(",", map { $_ // "u" } @_) }; print $g->(${$q[0]}), "\n";
