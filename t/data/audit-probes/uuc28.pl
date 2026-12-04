my %h = (a=>1,b=>2); for my $e (%h) { $e .= "x" } print join(",", map {"$_$h{$_}"} sort keys %h), "\n";
