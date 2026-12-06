my $x = 1; my $y = 2; my $g = sub { my $v = \$_[0]; ($x, $y) = ($y, $x); $$v // "u" }; print $g->($x), "\n";
