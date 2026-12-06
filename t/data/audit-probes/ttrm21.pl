my @a = (3, 1, 2); my ($min) = sort { $a <=> $b } @a; my $max = (sort { $a <=> $b } @a)[-1]; print "$min$max\n";
