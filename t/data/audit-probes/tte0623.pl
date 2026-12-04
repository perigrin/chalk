my $x = 1; sub c { $x = 9; "c" } my $s = ($x += 1) . "," . c(); print "$s\n";
