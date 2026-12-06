my $x = "ab"; my $g = sub { substr($x, 0, 1) = "z"; $_[0] // "u" }; print $g->($x), "\n";
