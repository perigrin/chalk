my $x = 1; sub c { do { $_ = 9 for $x; 0 }; "c" } my $s = $x . "," . c(); print "$s\n";
