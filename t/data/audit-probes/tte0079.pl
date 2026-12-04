my $x = "ab"; sub c { chop($x); "c" } my $s = $x . "," . c(); print "$s\n";
