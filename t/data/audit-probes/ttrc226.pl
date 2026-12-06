my $x = "a"; sub c { $x = 9; "c" } my $s = (do { 1; $x }) . c(); print "$s\n";
