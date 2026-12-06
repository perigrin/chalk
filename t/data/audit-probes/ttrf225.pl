my $x = 1; my $g = sub { $x x= 3; join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
