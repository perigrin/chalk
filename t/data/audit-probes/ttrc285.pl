my $x = "a"; sub c { $x = 9; "c" } my $s = (eval { $x }) . c(); print "$s\n";
