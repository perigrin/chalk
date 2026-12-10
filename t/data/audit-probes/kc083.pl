my %h; for my $k (qw(a b a)) { $h{$k} //= []; push @{ $h{$k} }, length $k } print scalar(@{ $h{a} }), scalar(@{ $h{b} }), "\n";
