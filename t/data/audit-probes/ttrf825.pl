my $x = 1; my $g = sub { eval { $x = 9; die "d\n" }; my $v = shift; $v // "u" }; print $g->($x), "\n";
