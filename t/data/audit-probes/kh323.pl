my @a = ('bc', 'a'); my @s = sort { chop $a if length $a > 1; $a cmp $b } @a; print "[@a][@s]\n";
