my %h = (a => 'ab', b => ''); for my $e (@h{qw(a b)}) { printf "<%s>", $e || 'z'; $e .= '!'; print "[$e]" } print "[$h{a}$h{b}]\n";
