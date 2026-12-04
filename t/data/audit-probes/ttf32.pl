my $x = "abc"; sub c { $x = "zzz"; "c" } my @l = (ucfirst($x), lcfirst($x), c()); print "@l\n";
