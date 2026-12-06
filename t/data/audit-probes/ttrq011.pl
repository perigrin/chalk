my $x = 1; our $y; *y = \$x; $x = 7; print "$y\n";
