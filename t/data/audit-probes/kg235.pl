sub f { return ('ab', 'cd') } for my $e (f()) { my $r = \$e; print "<$e>"; my $t = 1; $t++; $$r = "z$t"; print "[$e]"; } print "\n";
