my @a = ('cd', 'ab'); my @o = sort { lc($a) cmp lc($b) } @a; $o[0] .= '!'; print "[@o][@a]\n";
