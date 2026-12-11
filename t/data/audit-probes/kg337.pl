open my $fh, '>', \my $buf; my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { print $fh "<$e>"; $e .= '!' } close $fh; print "[$buf][$h{a}$h{b}]\n";
