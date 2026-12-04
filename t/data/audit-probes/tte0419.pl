my $r = [1, 2]; my $keep = $r; sub c { $r = [7, 8]; "c" } my $s = $r->@* . "," . c(); print "$s\n";
