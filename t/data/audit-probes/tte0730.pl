my $x = "ab"; my $g = sub { $x = "CD"; join(",", map { $_ // "u" } @_) }; print $g->(lc($x)), "\n";
