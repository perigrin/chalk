my $x = 1; my $g = sub { $x **= 2; $x <<= 1; join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
