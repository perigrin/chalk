package Q; sub by { $Q::a cmp $Q::b } package main; my @a = ('b', 'a', 'c'); my @s = sort Q::by @a; print "[@s]\n";
