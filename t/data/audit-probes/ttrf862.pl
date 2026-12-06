my $x = 1; my $g = sub { my $i = 0; while ($i++ < 1) { undef $x }; join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
