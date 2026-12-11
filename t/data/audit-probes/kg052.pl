my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { $e .= '!'; print unpack("A*", pack("A*", $e)); print "[$e]" } print "[$h{a}$h{b}]\n";
