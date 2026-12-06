my $x = "a"; sub c { $x = 9; "c" } my $s = (scalar($x)) . c(); print "$s\n";
