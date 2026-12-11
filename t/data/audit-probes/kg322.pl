my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { my $c = sub { $e }; $e .= '!'; print "[", $c->(), "]" } print "[$h{a}$h{b}]\n";
