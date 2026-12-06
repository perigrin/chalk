my $x = 1; my $g = sub { $_ = 9 for $x; $_[0] // "u" }; print $g->($x), "\n";
