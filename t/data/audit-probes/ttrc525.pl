my $x = "a"; sub c { $x = 9; "c" } my $s = ($x . "") . c(); print "$s\n";
