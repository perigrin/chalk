my $x = 1; my $g = sub { $_ = 9 for $x; join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
