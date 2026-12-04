my $x = 1; sub c { undef($x); "c" } my $s = $x . "," . c(); print "$s\n";
