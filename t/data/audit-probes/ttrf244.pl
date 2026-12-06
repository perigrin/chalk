my $x = 1; my $g = sub { $x **= 2; $x <<= 1; my $v = shift; $v // "u" }; print $g->($x), "\n";
