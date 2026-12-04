my $x = 0; my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->($x, ($x ||= 5)), "\n";
