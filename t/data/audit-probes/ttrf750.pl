my $x = [1, 2]; my $g = sub { my $h = sub { undef $x }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
