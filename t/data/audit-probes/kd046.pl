my %h = (k => 'ab'); chop($h{j} = $h{k}); print "$h{j} $h{k}\n";
