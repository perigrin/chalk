my @a = ('ab'); sub f { my $r = \$_[0]; $$r .= 'z' } f($a[0]); f(my $x = $a[0]); print "$a[0] $x\n";
