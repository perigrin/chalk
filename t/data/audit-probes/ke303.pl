my %h = (k => 'ab'); print sprintf('%s|%s', $h{k}, ($h{k} =~ s/a/A/r)), " $h{k}\n";
