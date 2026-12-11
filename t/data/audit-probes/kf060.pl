sub g { my $r = \$_[0]; $$r .= '!' } sub f { return ('ab') } for my $e (f()) { g($e); print "[$e]" } print "\n";
