use v5.38; package Q { our $v = "set"; my $w = $v . "2"; sub w { $w } } say Q::w(), $Q::v;
