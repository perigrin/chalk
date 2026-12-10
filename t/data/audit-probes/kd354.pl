my %h = (k => 'ab'); for my $e (my $x = $h{k}) { sub f { $_[0] .= 'z' } f($e); print "$x " } print "$h{k}\n";
