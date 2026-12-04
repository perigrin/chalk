my $x = 1; sub c { $x = 9; "c" } my $s = scalar($x) . "," . c(); print "$s\n";
