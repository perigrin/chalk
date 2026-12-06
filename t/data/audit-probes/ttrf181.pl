my $x = "ab"; my $g = sub { my $h = sub { substr($x, 0, 1) = "z" }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
