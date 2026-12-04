my $x = 1; my $t; sub c { $t = 9; "c" } my $s = ($t = $x) . "," . c(); print "$s\n";
