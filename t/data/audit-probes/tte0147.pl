our $x = 1; sub c { $x = 9; "c" } my $s = $main::x . "," . c(); print "$s\n";
