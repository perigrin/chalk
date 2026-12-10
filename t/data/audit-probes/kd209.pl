my %h = (k => 'v'); sub f { $_[0] .= 'z' } f($h{k}); f($h{new}); print join(',', map { "$_=$h{$_}" } sort keys %h), "\n";
