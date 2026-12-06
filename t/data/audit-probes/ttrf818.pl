my $x = 1; my $g = sub { my $h = sub { { local $_ = 5; $x = $_ } }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
