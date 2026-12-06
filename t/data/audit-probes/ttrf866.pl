my $x = 1; my $g = sub { my $i = 0; while ($i++ < 1) { undef $x }; $_[0] // "u" }; print $g->($x), "\n";
