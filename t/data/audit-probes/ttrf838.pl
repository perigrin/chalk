my $x = 1; my $g = sub { if ($x) { undef $x }; $_[0] // "u" }; print $g->($x), "\n";
