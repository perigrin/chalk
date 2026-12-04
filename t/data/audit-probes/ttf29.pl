my $x = "abc"; sub c { $x = "zzz"; "c" } my @l = ($x x 2, c()); print "@l\n";
