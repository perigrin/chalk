my $x = 1; my $rx = \$x; my $g = sub { $$rx = 9; join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
