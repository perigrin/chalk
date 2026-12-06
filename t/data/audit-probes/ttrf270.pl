my $x = 1; my $rx = \$x; my $g = sub { my $v = \$_[0]; $$rx = 9; $$v // "u" }; print $g->($x), "\n";
