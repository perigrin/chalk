my $x = 1; my $g = sub { undef $x for 1; join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
