my @x = (1, 2); sub c { push @x, 3; "c" } my $s = ($#x) . c(); print "$s\n";
