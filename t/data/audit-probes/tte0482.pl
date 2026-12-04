my $x = 1; my $z = 0; my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->(($z || $x), ($x = 9)), "\n";
