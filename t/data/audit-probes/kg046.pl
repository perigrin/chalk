sub sub_ul { local $_ = $_[0]; print "<$_>" } sub f { return ('ab', 'cd') } for my $e (f()) { sub_ul($e); $e .= '!'; print "[$e]" } print "\n";
