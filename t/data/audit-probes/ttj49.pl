my @a = (1..5); my @rot = (@a[2..$#a], @a[0..1]); push @a, shift @a for 1..2; my @b = (1..5); unshift @b, pop @b; my @c = (1..5); @c = reverse @c[0..1], @c[2..4]; print "@rot|@a|@b|@c\n";
