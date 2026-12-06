my $x = 1; my $g = sub { my $q = \$x; $$q = 9; my $v = shift; $v // "u" }; print $g->($x), "\n";
