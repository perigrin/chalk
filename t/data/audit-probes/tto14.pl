my $x = 1; my $g = sub { undef $x if $_[1]; $_[0] // "u" }; print $g->($x, 0), $g->($x, 1), "\n";
