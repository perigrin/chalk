my $x = 1; my $r = \$x; my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->($$r, ($x = 9)), "\n";
