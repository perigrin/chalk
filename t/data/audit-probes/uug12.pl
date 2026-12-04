use v5.38; my $o = bless {}, "K"; my $cls = "K"; say $o isa $cls ? "y" : "n"; say !($o isa Z) ? "y" : "n";
