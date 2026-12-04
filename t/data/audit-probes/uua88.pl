my @a = ([2,"b"],[1,"a"]); my @s = map { $_->[1] } sort { $a->[0] <=> $b->[0] } @a; print "@s\n";
