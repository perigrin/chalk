my %h = (a => [1], b => [2]); push $h{$_}->@*, 0 for sort keys %h; print join(';', map { "@{$h{$_}}" } sort keys %h), "\n";
