my $x = 1; my $rx = \$x; my $g = sub { my $h = sub { undef $$rx }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
