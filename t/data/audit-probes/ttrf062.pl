my $x = 1; my $g = sub { $x++; my $v = shift; $v // "u" }; print $g->($x), "\n";
