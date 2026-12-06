my $x = "a"; sub c { $x = 9; "c" } my $s = (substr($x, 0, 1)) . c(); print "$s\n";
