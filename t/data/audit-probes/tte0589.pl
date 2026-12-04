my $x = 1; sub c { $x = 9; "c" } my $s = $x + 0 . "," . c(); print "$s\n";
