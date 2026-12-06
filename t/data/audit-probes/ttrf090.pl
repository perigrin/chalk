my $x = "ab"; my $g = sub { chop $x; my $v = shift; $v // "u" }; print $g->($x), "\n";
