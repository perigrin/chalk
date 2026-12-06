my $x = 1; my $rx = \$x; print join(",", grep { undef $x; 1 } $$rx), "\n";
