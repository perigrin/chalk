my %h = (k => 'ab'); sub g { $_[0] .= 'z' } sub f { goto &g } f($h{k}); print "$h{k}\n";
