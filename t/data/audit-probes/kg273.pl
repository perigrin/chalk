my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { open my $fh, '<', \"zz"; read $fh, $e, 1, 2; print "[$e]"; } print "[$h{a}$h{b}]\n";
