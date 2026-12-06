my $x = 1; my $rx = \$x; my $g = sub { undef $$rx; my $v = shift; $v // "u" }; print $g->($x), "\n";
