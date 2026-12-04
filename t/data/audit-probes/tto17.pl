my $x = 1; my $g = sub { undef $x; map { $_ // "u" } @_ }; print $g->($x, $x), "\n";
