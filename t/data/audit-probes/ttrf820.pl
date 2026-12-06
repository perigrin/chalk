my $x = 1; my $g = sub { eval { $x = 9; die "d\n" }; join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
