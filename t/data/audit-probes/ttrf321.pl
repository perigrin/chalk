my $x = 1; my $g = sub { my $h = sub { for my $e ($x) { $e = 9 } }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
