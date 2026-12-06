my $x = 1; my $g = sub { my $h = sub { $x **= 2; $x <<= 1 }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
