sub g { $_[0]++; $_[0] } my %h = (k => 'Az'); print g($h{k}), " $h{k}\n";
