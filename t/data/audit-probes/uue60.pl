my @a = (1,2,3,4,5); my @r = splice(@a, 1, 2, "a", "b", "c"); print "@a|@r\n"; my $l = splice(@a, -2); print "$l|@a\n"; splice(@a); print scalar(@a), "\n";
