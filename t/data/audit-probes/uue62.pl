my @a = (1,2,3); my @b = (@a, @a); my @c = (@a) x 2; push @b, @b; print scalar(@b), "@c\n"; push @a, @a; print "@a\n"; unshift @a, @a[0,1]; print "@a\n";
