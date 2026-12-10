my %h; my $t = $h{a} //= {}; $t->{x} = 1; my $l = $h{list} ||= []; push @$l, 1, 2; print "$h{a}{x} ", scalar @{ $h{list} }, "\n";
