my $x = 1; my $g = sub { $x = $x + 1 for 1 .. 3; my $v = shift; $v // "u" }; print $g->($x), "\n";
