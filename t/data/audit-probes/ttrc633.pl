my $x = "a"; sub c { $x = 9; "c" } my $s = (local $_ = $x) . c(); print "$s\n";
