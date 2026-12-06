my $x = 1; my $g = sub { my $h = sub { sub { $x = 9 }->() }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
