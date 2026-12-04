my $x = 1; my $g = sub { $x = 9; join(",", map { $_ // "u" } @_) }; print $g->(($x .= "a")), "\n";
