my $x = 1; sub w { $_[0] = 9 } my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->($x, (w($x))), "\n";
