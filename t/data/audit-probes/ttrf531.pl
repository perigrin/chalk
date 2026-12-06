my @x = (1, 2); my $g = sub { my $h = sub { $_++ for @x }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x[0]), "\n";
