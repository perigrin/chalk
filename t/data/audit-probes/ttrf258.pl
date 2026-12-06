my $x = "ab"; my $g = sub { pos($x) = 1; my $v = shift; $v // "u" }; print $g->($x), "\n";
