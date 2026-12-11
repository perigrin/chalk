sub f { return ('ab', 'cd') } for my $e (f()) { my $r = \substr($e, 0, 1); $$r = 'Q'; print "[$e]"; } print "\n";
