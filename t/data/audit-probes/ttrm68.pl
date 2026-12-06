sub key { $_[0] % 3 } my @s = sort { key($a) <=> key($b) or $a <=> $b } 1 .. 7; print "@s\n";
