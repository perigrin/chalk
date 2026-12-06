my $x = 1; my $g = sub { if ($x) { undef $x }; join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
