my $r = [1, 2]; my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->($r->[0], ($r->[0] = 9)), "\n";
