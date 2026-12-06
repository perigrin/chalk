my $x = "ab"; my $g = sub { pos($x) = 1; join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
