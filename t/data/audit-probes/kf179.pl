my @a = ('ab', 'cd'); my $x = 'ef'; for my $e ($x, @a) { $e .= '!'; print "[$e]" } print "[@a $x]\n";
