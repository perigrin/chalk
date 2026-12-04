my $by = sub { $b <=> $a }; my @s = sort $by (10, 9, 100); print "@s\n";
