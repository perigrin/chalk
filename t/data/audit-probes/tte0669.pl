my $x = "abc"; my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->(substr($x, 0, 1), ($x = "xyz")), "\n";
