my $x = 1; my $r = \$x; my $rr = \$r; my $s = join ",", $$$rr, do { $x = 9; "d" }; print "$s\n";
