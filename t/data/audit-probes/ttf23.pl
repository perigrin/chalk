my $x = "abc"; sub c { $x = "zzz"; "c" } my @l = (substr($x, 1, 1), c()); print "@l\n";
