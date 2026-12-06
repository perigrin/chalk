my $x = 1; my $g = sub { $x .= "a"; join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
