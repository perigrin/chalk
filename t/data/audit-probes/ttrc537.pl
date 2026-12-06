my $x = "a"; sub c { $x = 9; "c" } my $s = ($x x 1) . c(); print "$s\n";
