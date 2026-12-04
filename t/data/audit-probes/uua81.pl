my @a = (3,1,2); my @s = sort { $a <=> $b } @a; my @r = sort { $b <=> $a } @a; my @t = sort @a; print "@s|@r|@t\n";
