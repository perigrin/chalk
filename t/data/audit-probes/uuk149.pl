my $x = 1; sub rf { \$x } my $s = join ",", ${rf()}, do { $x = 9; "d" }; print "$s\n";
