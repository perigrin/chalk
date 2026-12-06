my $x = "a"; sub c { $x = 9; "c" } my $s = ($x || "d") . c(); print "$s\n";
