my @x = (1, 2); my $g = sub { my $h = sub { unshift @x, 0 }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->(@x), "\n";
