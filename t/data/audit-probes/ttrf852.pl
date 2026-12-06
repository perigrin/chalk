my $x = 1; my $g = sub { undef $x for 1; $_[0] // "u" }; print $g->($x), "\n";
