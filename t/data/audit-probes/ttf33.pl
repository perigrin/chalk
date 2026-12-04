my $x = "abc"; sub c { $x = "zzz"; "c" } my @l = (join("-", $x, $x), c()); print "@l\n";
