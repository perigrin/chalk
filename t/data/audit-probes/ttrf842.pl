my $x = 1; print join(",", grep { if ($x) { undef $x }; 1 } $x), "\n";
