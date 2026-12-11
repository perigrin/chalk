use experimental 'refaliasing'; sub f { return ('ab', 'cd') } for my $e (f()) { \my $x = \$e; $x .= '!'; print "[$e]"; } print "\n";
