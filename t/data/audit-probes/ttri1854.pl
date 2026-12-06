use strict; my $o = {}; $o->{n}++; $o->{s} .= "a"; $o->{l}[2] = 1; $o->{h}{k} //= 5; print join(",", map { "$_=" . (ref $o->{$_} || $o->{$_}) } sort keys %$o), "\n";
