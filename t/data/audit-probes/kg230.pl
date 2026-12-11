my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { my $r = \$e; print "<$$r>"; $$r .= '!'; print "[$e]"; } print "[@a @b]\n";
