my %h = (ab => 1, cd => 2); my @a = ('ab', 'cd'); for my $e (@a) { printf "<%s=%s>", $e, $h{$e}; $e .= '!'; print "[$e]" } print "[@a]\n";
