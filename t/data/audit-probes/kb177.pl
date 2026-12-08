my @a = (1, 2, 3); my ($x, @rest) = @a; $rest[0] = 9; print "$x @rest|@a\n";
