my @a = (1..6); my @r = splice(@a, 1, 2); my @s = splice(@a, -1); my @t = splice(@a, 1, 1, "x", "y"); splice(@a, 1, 0, "i"); my @u = splice(@a, 2); print "@r|@s|@t|@u|@a\n";
