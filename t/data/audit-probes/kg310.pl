my @a = ('b', 'a'); for my $e (@a) { my @s = sort { $a cmp $b } @a; $e .= '!'; print "[@s][$e]" } print "[@a]\n";
