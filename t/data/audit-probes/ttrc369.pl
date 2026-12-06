my $x = "a"; sub c { $x = "zz"; "c" } my $s = (substr($x, 0)) . c(); print "$s\n";
