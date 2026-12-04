my @a = qw(b A c); my @s = sort { lc($a) cmp lc($b) } @a; print "@s\n"; my @r = reverse sort { lc($a) cmp lc($b) } @a; print "@r\n";
