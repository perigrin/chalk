my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { print unpack("A*", pack("A*", $e)); $e .= '!'; print "[$e]" } print "[$h{a}$h{b}]\n";
