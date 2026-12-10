my @a = ('b', 'a', 'c'); my $n = 0; my @s = sort { $n++; $a cmp $b } @a; print "@s|@a ", ($n > 0 ? 1 : 0), "\n";
