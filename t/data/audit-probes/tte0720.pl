my $x = "ab"; my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->(lc($x), ($x = "CD")), "\n";
