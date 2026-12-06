my $x = "ab"; my $g = sub { substr($x, 0, 1) = "z"; join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
