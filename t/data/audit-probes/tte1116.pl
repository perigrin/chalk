my $x = 0; sub c { $x ||= 5; "c" } my $s = $x . "," . c(); print "$s\n";
