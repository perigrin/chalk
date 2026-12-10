sub f { return ('ab', 'cd') } for my $e (f()) { my $r = \$e; $$r .= '!'; print "[$e]" } print "\n";
