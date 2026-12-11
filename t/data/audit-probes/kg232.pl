my @a = ('ab', 'cd'); for my $e (@a) { my $r = \$e; print "<$$r>"; $$r .= '!'; print "[$e]"; } print "[@a]\n";
