my $x = "abc"; sub c { $x = "zzz"; "c" } my @l = (sprintf("%s", $x), c()); print "@l\n";
