my @o = (2, 0, 1); my @d = qw(a b c); my @s = sort { $o[$a] <=> $o[$b] } 0 .. 2; print "@d[@s]\n";
