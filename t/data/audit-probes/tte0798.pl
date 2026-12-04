my @x = (1, 2); my $r = \@x; my $g = sub { $x[0] = 9; join(",", map { $_ // "u" } @_) }; print $g->($$r[0]), "\n";
