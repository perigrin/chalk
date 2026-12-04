my $x = "abc"; sub c { $x = "xyz"; "c" } my $s = substr($x, 0, 1) . "," . c(); print "$s\n";
