my %h = (a => 'xy', b => 'zy'); for my $e (@h{'a', 'b'}) { $e =~ s/y/Y/ } print "$h{a}$h{b}\n";
