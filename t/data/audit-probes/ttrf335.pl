my $x = 1; my $g = sub { my $h = sub { $_ = 9 for $x }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
