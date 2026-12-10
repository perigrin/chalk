my %h; for my $k (qw(a b a)) { push @{ $h{$k} }, $k; print scalar @{ $h{$k} } } print "\n";
