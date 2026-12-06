my @x = (1, 2); my $g = sub { $_++ for @x; join ",", map { $_ // "u" } @_ }; print $g->($x[0]), "\n";
