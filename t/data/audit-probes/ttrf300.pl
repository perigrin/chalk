my $x = 1; my $rx = \$x; my $g = sub { undef $x; my $v = shift; $v // "u" }; print $g->($$rx), "\n";
