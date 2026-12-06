my $x = "a"; sub c { $x = 9; "c" } my $s = ($x && $x) . c(); print "$s\n";
