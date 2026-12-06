my $x = 1; my $g = sub { my $q = \$x; $$q = 9; join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
