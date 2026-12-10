my @a = (5, 3, 9); my ($min) = sort { $a <=> $b } @a; my $max = (sort { $b <=> $a } @a)[0]; print "$min $max @a\n";
