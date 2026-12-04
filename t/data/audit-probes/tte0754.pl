local $_ = 1; my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->($_, ($_ = 9)), "\n";
