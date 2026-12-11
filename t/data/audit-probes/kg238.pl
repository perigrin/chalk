sub w { ${$_[0]} .= '!' } sub f { return ('ab', 'cd') } for my $e (f()) { w(\$e); print "[$e]"; } print "\n";
