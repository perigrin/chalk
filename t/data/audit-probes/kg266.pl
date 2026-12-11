use experimental 'refaliasing'; my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { \my $x = \$e; $x .= '!'; print "[$e]"; } print "[@a @b]\n";
