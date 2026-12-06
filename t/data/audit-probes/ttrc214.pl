my $x = "a"; sub c { $x = 9; "c" } my $s = (do { $x }) . c(); print "$s\n";
