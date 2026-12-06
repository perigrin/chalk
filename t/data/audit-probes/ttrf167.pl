my $x = 1; my $y = 2; my $g = sub { my $h = sub { ($x, $y) = ($y, $x) }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
