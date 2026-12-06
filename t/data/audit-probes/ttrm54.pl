my @s = sort { $b cmp $a } qw(a b c); my @t = reverse sort { $a cmp $b } qw(a b c); print "@s|@t\n";
