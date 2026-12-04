my $x = "a"; my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->($x, ($x x= 2)), "\n";
