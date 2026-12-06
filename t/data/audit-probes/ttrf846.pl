my $x = 1; my $g = sub { my $h = sub { if ($x) { undef $x } }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
