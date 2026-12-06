my $x = "ab"; my $g = sub { substr($x, 0, 1) = "z"; my $v = shift; $v // "u" }; print $g->($x), "\n";
