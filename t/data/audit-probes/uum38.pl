my $o = { n => 1 }; sub f { $_[0]{n}++; $_[0] = undef } f($o); print defined $o ? "d" : "u", "\n"; my $p = { n => 1 }; sub g { my $s = shift; $s->{n}++; $s = undef } g($p); print $p->{n}, "\n";
