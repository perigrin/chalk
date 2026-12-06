my $x = "a"; sub c { $x = "z"; "c" } my $s = (reverse($x)) . c(); print "$s\n";
