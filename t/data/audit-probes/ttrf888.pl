my $x = 1; my $g = sub { my $h = sub { $x = $x + 1 for 1 .. 3 }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
