my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { my $r = \$e; print "<$e>"; my $t = 1; $t++; $$r = "z$t"; print "[$e]"; } print "[@a @b]\n";
