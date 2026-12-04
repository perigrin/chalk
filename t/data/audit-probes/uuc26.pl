my %h = (a=>1,b=>2); for my $e (@h{qw(a b)}) { $e *= 2 } print "$h{a}$h{b}\n";
