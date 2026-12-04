my ($x, $y) = (1, 2); my $g = sub { ($x, $y) = (); join ",", map { $_ // "u" } @_ }; print $g->($x, $y), "\n";
