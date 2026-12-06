my $x = "ab"; my $g = sub { my $h = sub { pos($x) = 1 }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
