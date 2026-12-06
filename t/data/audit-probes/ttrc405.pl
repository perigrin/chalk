my @x = (1, 2); sub c { push @x, 3; "c" } my $s = ($x[-1]) . c(); print "$s\n";
