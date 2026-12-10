my %h = (k => 'hello'); substr($h{k}, 0, 1) = 'J'; substr($h{k}, -1, 1, 'O'); print "$h{k}\n";
