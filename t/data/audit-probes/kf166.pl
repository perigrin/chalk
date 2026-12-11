sub g { my $r = \$_[0]; $$r .= '!' } sub f { return ('ab', 'cd') } for my $e (f()) { g($e); print "[$e]" } print "\n";
