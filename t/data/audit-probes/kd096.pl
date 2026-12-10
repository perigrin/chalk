my %h = (k => [1 .. 4]); splice @{ $h{k} }, 1, 1; print "@{$h{k}}\n";
