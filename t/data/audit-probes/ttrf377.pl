my $x = 1; sub st { $x = 9 } my $g = sub { my $h = sub { st() }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
