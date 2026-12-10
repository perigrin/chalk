my $d = {l => [ 'ab', 'cd' ]}; for my $e (@{ $d->{l} }) { $e =~ s/./X/; print "@{$d->{l}} " } print "\n";
