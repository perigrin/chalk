my @a = ("b", "a"); sub peek { print "<$a>"; 0 } my @s = sort { peek() || $a cmp $b } @a; print "[@s]\n";
