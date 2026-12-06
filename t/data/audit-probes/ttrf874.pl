my $x = 1; my $g = sub { my $h = sub { my $i = 0; while ($i++ < 1) { undef $x } }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
