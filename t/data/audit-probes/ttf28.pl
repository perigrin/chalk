my $x = "abc"; sub c { $x = "zzz"; "c" } my @l = ("$x!", c()); print "@l\n";
