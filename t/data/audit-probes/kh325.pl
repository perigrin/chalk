my @a = ('bc', 'a'); my @s = sort { substr($a, 0, 1) = 'Z' if length $a > 1; $a cmp $b } @a; print "[@a][@s]\n";
