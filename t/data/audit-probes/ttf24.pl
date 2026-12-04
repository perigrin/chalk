my $x = "abc"; sub c { $x = "zzz"; "c" } my @l = (uc $x, c()); print "@l\n";
