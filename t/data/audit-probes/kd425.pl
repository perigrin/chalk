my %h = (k => 'ab'); my $x; for my $e ($x = $h{k}) { sub f { $_[0] .= 'z' } f($e); print "$x\n" }
