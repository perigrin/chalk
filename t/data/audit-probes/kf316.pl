my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { $e =~ s/./X/ if $e =~ /a/ } print "[$h{a}$h{b}]\n";
