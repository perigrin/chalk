my $x = 1; my $g = sub { $x = undef; $_[0] // "u" }; print $g->($x), "\n";
