my @a = (1,2,3); for my $e (sort { $b <=> $a } @a) { $e *= 2 } print "@a\n";
