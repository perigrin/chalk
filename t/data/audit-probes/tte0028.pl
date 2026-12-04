my $x = 1; sub c { $x++; "c" } my $s = $x . "," . c(); print "$s\n";
