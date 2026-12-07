my %h = (a => [1, 2], b => [3]); print join("; ", map { "$_=" . join(",", @{ $h{$_} }) } sort keys %h), "\n";
