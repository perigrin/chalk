my $x = "abc"; sub c { $x = "zzz"; "c" } my @l = (index($x, "c"), c()); print "@l\n";
