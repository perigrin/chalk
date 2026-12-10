my $d = {l => [ 'ab', 'cd' ]}; for my $e ($d->{l}->@*) { $e =~ tr/a-z/A-Z/; print "@{$d->{l}} " } print "\n";
