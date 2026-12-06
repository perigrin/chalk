my $x = 1; my $g = sub { my $q = \$x; $$q = 9; $_[0] // "u" }; print $g->($x), "\n";
