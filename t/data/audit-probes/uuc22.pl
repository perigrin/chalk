my @a = (1,2,3); for my $e (grep { $_ > 1 } @a) { $e *= 2 } print "@a\n";
