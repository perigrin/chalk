my %h = (a => 'xy', b => 'zy'); for my $e (@h{'a', 'b'}) { $e =~ tr/y/Y/; print "$h{a}$h{b} " } print "\n";
