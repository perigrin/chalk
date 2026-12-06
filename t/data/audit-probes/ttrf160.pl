my $x = 1; my $y = 2; my $g = sub { ($x, $y) = ($y, $x); my $v = shift; $v // "u" }; print $g->($x), "\n";
