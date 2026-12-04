my $x = 1; my $t; my $g = sub { $t = 9; join(",", map { $_ // "u" } @_) }; print $g->(($t = $x)), "\n";
