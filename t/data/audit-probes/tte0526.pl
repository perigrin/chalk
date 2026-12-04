my $x = 1; my $z; my $g = sub { $x = 9; join(",", map { $_ // "u" } @_) }; print $g->(($z // $x)), "\n";
