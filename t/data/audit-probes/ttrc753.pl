my $x = "a"; sub c { $x = "z"; "c" } my $s = ($x =~ /(a)/) . c(); print "$s\n";
