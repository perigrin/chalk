my $x = 1; my $rx = \$x; my $g = sub { undef $$rx; join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
