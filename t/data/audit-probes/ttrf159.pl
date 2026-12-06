my $x = 1; my $y = 2; my $g = sub { ($x, $y) = ($y, $x); $_[0] // "u" }; print $g->($x), "\n";
