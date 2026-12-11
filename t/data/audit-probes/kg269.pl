my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { my $r = \substr($e, 0, 1); $$r = 'Q'; print "[$e]"; } print "[$h{a}$h{b}]\n";
