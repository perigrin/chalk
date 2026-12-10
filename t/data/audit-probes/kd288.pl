my %h = (k => 'ab'); sub f { for (@_) { $_ .= 'z' } } f($h{k}, my $x = 'c'); print "$h{k} $x\n";
