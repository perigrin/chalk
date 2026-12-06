my $x = 1; my $rx = \$x; my $g = sub { my $h = sub { $$rx = 9 }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
