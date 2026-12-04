my $x = "ab"; sub c { $x = "CD"; "c" } my $s = lc($x) . "," . c(); print "$s\n";
