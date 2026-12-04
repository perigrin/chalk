my %h = (a => 1); sub f { $_[0] *= 10 } f($h{a}); f($h{new}); f($_) for values %h; { no warnings; print join(",", map { "$_=$h{$_}" } sort keys %h), "\n"; }
