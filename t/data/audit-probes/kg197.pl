my @a = ('ab', 'cd'); for my $e (@a) { my @l = ($e, 'x'); my $s = sprintf("<%s %s>", @l); $e .= '!'; print "$s[$e]" } print "[@a]\n";
