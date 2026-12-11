my @a = ('b', 'a'); for my $e (sort { $a cmp $b } @a) { print "<$e>"; $e .= '!' } print "[@a]\n";
