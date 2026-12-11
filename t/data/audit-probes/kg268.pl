use experimental 'refaliasing'; my @a = ('ab', 'cd'); for my $e (@a) { \my $x = \$e; $x .= '!'; print "[$e]"; } print "[@a]\n";
