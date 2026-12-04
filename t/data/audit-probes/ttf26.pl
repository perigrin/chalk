my $x = "abc"; sub c { $x = "zzz"; "c" } my @l = (reverse($x) . "", c()); print "@l\n";
