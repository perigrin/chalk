my $x = "ab"; my $g = sub { chop $x; $_[0] // "u" }; print $g->($x), "\n";
