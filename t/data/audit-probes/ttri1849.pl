use strict; my $o = {}; my $c = $o->{a}{b}{c}; print join(",", sort keys %$o), join(",", sort keys %{$o->{a}}), "\n";
