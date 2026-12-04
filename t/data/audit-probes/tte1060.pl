my $x = 1; my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->($x, (do { $_ = 9 for $x; 0 })), "\n";
