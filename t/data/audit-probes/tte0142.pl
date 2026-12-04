our $x = 1; my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->($main::x, ($x = 9)), "\n";
