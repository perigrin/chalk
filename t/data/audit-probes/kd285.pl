my %h = (k => 'ab'); sub f { &g } sub g { $_[0] .= 'z' } f($h{k}); print "$h{k}\n";
