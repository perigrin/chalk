my $x = 1; print join(",", grep { my $q = \$x; $$q = 9; 1 } $x), "\n";
