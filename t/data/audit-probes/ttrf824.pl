my $x = 1; my $g = sub { eval { $x = 9; die "d\n" }; $_[0] // "u" }; print $g->($x), "\n";
