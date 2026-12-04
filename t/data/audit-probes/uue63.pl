my @a = (3,1,2); my @b = reverse sort { $a <=> $b } @a; my @c = sort { $b <=> $a } @a; my $j = join "", reverse @a; print "@b|@c|$j\n";
