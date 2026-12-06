my $x = 1; my $g = sub { my $h = sub { my $q = \$x; $$q = 9 }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
