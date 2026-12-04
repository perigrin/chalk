my $x = 1; my $y = 5; sub c { ($x, $y) = ($y, $x); "c" } my $s = $x . "," . c(); print "$s\n";
