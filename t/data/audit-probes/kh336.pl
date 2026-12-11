my @a = ('b', 'a'); my @s = sort { $a cmp $b } map { $_ } @a; $s[0] .= '!'; print "[@a][@s]\n";
