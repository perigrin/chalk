my %x = (k => 1); sub c { %x = (j => 2); "c" } my $s = (keys %x) . c(); print "$s\n";
