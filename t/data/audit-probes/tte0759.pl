local $_ = 1; sub c { $_ = 9; "c" } my $s = $_ . "," . c(); print "$s\n";
