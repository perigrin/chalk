my @a = ('ab', 'cd'); for my $e (@a) { my $s = sprintf('<%2$s %1$s>', $e, 'x'); $e .= '!'; print "$s[$e]" } print "[@a]\n";
