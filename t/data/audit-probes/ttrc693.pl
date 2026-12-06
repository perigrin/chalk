my $x = "a"; sub c { $x = "z"; "c" } my $s = (uc $x) . c(); print "$s\n";
