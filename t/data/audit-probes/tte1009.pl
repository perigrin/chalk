my $x = 1; my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->($x, (undef($x))), "\n";
