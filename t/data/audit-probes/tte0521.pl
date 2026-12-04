my $x = 1; my $z; sub c { $x = 9; "c" } my $s = ($z // $x) . "," . c(); print "$s\n";
