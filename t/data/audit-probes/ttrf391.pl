my $x = 1; sub st { undef $x } my $g = sub { my $h = sub { st() }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
