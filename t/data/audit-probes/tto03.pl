my $x = 1; my $g; $g = sub { undef $x; $_[0] // "u" }; print $g->($x), "\n";
