my $x = 1; print join(",", grep { my $i = 0; while ($i++ < 1) { undef $x }; 1 } $x), "\n";
