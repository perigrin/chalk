my $x = 1; my $g = sub { my $i = 0; while ($i++ < 1) { undef $x }; my $v = shift; $v // "u" }; print $g->($x), "\n";
