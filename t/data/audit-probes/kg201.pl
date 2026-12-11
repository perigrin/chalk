my %h; my @a = ('ab', 'cd'); for my $e (@a) { $h{$e} = length $e; $e .= '!'; print "[$e]" } print "[@a]", join(",", map { "$_=$h{$_}" } sort keys %h), "\n";
