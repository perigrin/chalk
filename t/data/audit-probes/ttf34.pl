my $x = "abc"; sub c { $x = "zzz"; "c" } my @l = (ord($x), chr(65), c()); print "@l\n";
