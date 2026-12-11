my %h = (ab => 1, cd => 2); my @a = ('ab', 'cd'); for my $e (@a) { print "<$h{$e}>"; $e .= '!'; print "[$e]<$h{$e}>" } print "[@a]\n";
