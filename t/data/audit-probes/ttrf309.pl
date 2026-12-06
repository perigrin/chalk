my $x = 1; my $g = sub { for my $e ($x) { $e = 9 }; join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
