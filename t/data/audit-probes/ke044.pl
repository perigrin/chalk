my %h = (k => 'ab'); sub g { $_[0] .= 'z'; print "$h{k} " } g($h{k}); print "$h{k}\n";
