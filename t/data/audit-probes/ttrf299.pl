my $x = 1; my $rx = \$x; my $g = sub { undef $x; $_[0] // "u" }; print $g->($$rx), "\n";
