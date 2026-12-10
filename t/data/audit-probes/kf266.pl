my $r = ['ab', 'cd']; for my $e (@$r) { $r = ['zz']; $e .= '!'; print "[$e]" } print "[@$r]\n";
