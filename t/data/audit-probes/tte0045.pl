my $x = 1; sub c { $x .= "z"; "c" } my $s = $x . "," . c(); print "$s\n";
