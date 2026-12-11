sub f { return ('ab', 'cd') } for my $e (f()) { my $r = \$e; print "<$$r>"; $$r .= '!'; print "[$e]"; } print "\n";
