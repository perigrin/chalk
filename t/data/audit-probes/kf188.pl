my @a = ('ab'); my $x = 'cd'; for my $e (@a, $x, 'ef') { $e .= '!' unless $e eq 'ef' } print "[@a $x]\n";
