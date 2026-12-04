my $x = 1; my $z = 0; sub c { $x = 9; "c" } my $s = ($z ? 0 : $x) . "," . c(); print "$s\n";
