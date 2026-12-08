my @a = (1 .. 5); my @s = @a[grep { $_ % 2 == 0 } 0 .. $#a]; $s[0] = 'x'; print "@s|@a\n";
