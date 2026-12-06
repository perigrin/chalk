my $x = 1; my $g = sub { $x = undef; join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
