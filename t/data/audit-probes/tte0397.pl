my $r = [1, 2]; my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->(@$r, ($r->[1] = 9)), "\n";
