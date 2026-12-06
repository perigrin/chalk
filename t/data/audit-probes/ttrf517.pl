my @x = (1, 2); my $g = sub { my $h = sub { @x[0, 1] = (8, 9) }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x[0]), "\n";
