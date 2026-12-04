my @x = (1, 2); sub c { push(@x, 9); "c" } my $s = pop(@x) . "," . c(); print "$s\n";
