my $x = "a"; sub c { $x = "z"; "c" } my $s = lc($x) . c(); my $i = index("abc" . $x, c()); print "$s $i\n";
