my $by = sub { $b <=> $a }; my @a = sort $by 3, 1, 2; print "@a\n";
