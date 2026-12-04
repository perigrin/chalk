my $x = 1; sub c { $x = 9; "c" } my $s = ($x && $x) . "," . c(); print "$s\n";
