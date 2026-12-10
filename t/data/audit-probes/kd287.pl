my %h = (k => 'ab'); sub g { $_[0] .= 'z' } sub f { g(@_) } f($h{k}); print "$h{k}\n";
