my @x = (1, 2); my $g = sub { push @x, 3; join ",", map { $_ // "u" } @_ }; print $g->(@x), "\n";
