my $x = [1, 2]; my $g = sub { undef $x; $_[0] // "u" }; print $g->($x), "\n";
