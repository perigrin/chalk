my $x = 1; my $g = sub { if ($x) { undef $x }; my $v = shift; $v // "u" }; print $g->($x), "\n";
