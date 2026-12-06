use strict; my $o = {}; my @c = @{$o->{l} // []}; print exists $o->{l} ? "viv" : "no", "\n";
