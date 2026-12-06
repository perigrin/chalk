my $x = "a"; sub c { $x = "z"; "c" } my $s = (($x =~ /(a)/)[0]) . c(); print "$s\n";
