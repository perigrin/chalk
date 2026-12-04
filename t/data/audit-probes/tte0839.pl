my $x = 1; my $cf = sub { $x }; my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->($cf->(), ($x = 9)), "\n";
