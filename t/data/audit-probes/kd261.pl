my %h = (k => 'ab'); sub f { $h{k} } my @o = map { $_ .= 'z' } f(); print "@o $h{k}\n";
