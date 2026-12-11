my %h = (ab => 1, cd => 2); sub f { return ('ab', 'cd') } for my $e (f()) { printf "<%s=%s>", $e, $h{$e}; $e .= '!'; print "[$e]" } print "\n";
