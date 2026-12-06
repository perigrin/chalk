my @x = (1, 2); my $g = sub { unshift @x, 0; join ",", map { $_ // "u" } @_ }; print $g->(@x), "\n";
