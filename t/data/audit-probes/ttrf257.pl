my $x = "ab"; my $g = sub { pos($x) = 1; $_[0] // "u" }; print $g->($x), "\n";
