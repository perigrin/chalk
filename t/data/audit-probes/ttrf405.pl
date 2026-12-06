my $x = 1; sub st { $_[0] = 9 } my $g = sub { my $h = sub { st($x) }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
