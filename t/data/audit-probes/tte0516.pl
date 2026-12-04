my $x = 1; my $z; my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->(($z // $x), ($x = 9)), "\n";
