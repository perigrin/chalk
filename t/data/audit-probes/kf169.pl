sub g { my $r = \$_[0]; $$r = 'z' } sub f { return ('ab') } for my $e (f()) { g($e); print "[$e]" } print "\n";
