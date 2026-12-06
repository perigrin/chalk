my $x = 1; my $rx = \$x; print join(",", grep { undef $$rx; 1 } $x), "\n";
