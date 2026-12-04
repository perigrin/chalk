my $x = "ab"; my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->($x, (chop($x))), "\n";
