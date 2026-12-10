my @a = ('xb', 'xa'); my @s = sort { $a cmp $b } @a; $s[0] .= 'z'; print "@s|@a\n";
