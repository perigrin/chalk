my $x = 1; my $g = sub { my $h = sub { eval { $x = 9; die "d\n" } }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
