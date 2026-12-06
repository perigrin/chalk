my @x = (1, 2); sub c { push @x, 3; "c" } my $s = (scalar(@x)) . c(); print "$s\n";
