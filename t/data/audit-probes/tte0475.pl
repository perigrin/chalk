my $x = 1; my $z = 0; my $g = sub { $x = 9; join(",", map { $_ // "u" } @_) }; print $g->(($z ? 0 : $x)), "\n";
