my %h = (k => 1); sub f { $h{k}++; $_[0] } print f($h{k}), f($h{k} + 0), "\n";
