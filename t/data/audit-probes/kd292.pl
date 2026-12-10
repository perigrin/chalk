my %h = (a => 1); sub f { $_[0] .= 'z' } f(keys %h); print join(',', keys %h), "\n";
