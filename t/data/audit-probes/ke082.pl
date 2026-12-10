my %h = (k => undef); for my $e ($h{k}) { $e //= 'd'; print "$h{k} " } print "$h{k}\n";
