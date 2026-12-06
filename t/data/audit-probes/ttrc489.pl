my %x = (k => 1); sub c { $x{k} = 9; "c" } my $s = (%x) . c(); print "$s\n";
