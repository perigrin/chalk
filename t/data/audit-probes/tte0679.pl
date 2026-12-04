my $x = "abc"; my $g = sub { $x = "xyz"; join(",", map { $_ // "u" } @_) }; print $g->(substr($x, 0, 1)), "\n";
